#!/usr/bin/env bash
# Generate a staging kernel signing key and produce detached module and PE
# signatures for system/kernel-unsigned.
#
# Usage:
#   tools/kernel-sign.sh gen-staging [--type rsa|ml-dsa-65] [--key PATH] [--cert PATH] [--append] [--force]
#   tools/kernel-sign.sh sign [--bundle DIR] [--key PATH|pkcs11:URI | --signer PROG]
#                             [--cert PATH] [--output FILE] [--repin] [--jobs N]
#
# The private key never enters git or a build sandbox. Staging keys default to
# .cache/keys/kernel-staging.key (gitignored), or kernel-staging-ml-dsa-65.key
# for --type ml-dsa-65; production deployments can pass
# a PKCS#11 URI (--key 'pkcs11:...') or an external signer (--signer PROG)
# implementing the CPS external signer protocol (CPS_SIGNER_PROTOCOL=1).
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"

usage() {
    cat >&2 <<'EOF'
usage:
  tools/kernel-sign.sh gen-staging [--type rsa|ml-dsa-65] [--key PATH] [--cert PATH] [--append] [--force]
  tools/kernel-sign.sh sign [--bundle DIR] [--key PATH|pkcs11:URI | --signer PROG]
                            [--cert PATH] [--output FILE] [--repin] [--jobs N]
EOF
    exit 2
}

default_cert=$top/recipes/system/kernel-unsigned/canopa-trusted-keys.pem
default_staging_key=$cache/keys/kernel-staging.key
work=
cleanup() { [[ -n $work ]] && rm -rf -- "$work"; }
trap cleanup EXIT

# Split a PEM certificate bundle into individual cert files under DIR and print
# their paths, one per line.
split_certs() {
    local bundle=$1 out_dir=$2
    awk -v dir="$out_dir" '
        /-----BEGIN CERTIFICATE-----/ { n++; file = sprintf("%s/cert-%03d.pem", dir, n); inside = 1 }
        inside { print > file }
        /-----END CERTIFICATE-----/ { close(file); inside = 0 }
        END { if (n == 0) exit 1 }
    ' "$bundle"
    find "$out_dir" -maxdepth 1 -name 'cert-*.pem' | sort
}

# Given a PEM bundle (one or more certs) and a key (file or pkcs11: URI), pick
# the single certificate matching the key's public key and write it to OUT.
select_matching_cert() {
    local bundle=$1 key=$2 out=$3 work=$4
    local -a certs=()
    mapfile -t certs < <(split_certs "$bundle" "$work/certs")
    ((${#certs[@]} > 0)) || die "$bundle contains no X.509 certificates"

    if [[ -n $key ]]; then
        local -a pkey_args=()
        if [[ $key == pkcs11:* ]]; then
            pkey_args+=(-provider pkcs11 -provider default)
        fi
        local key_pub cert_pub c
        key_pub=$(openssl pkey "${pkey_args[@]}" -in "$key" -pubout 2>/dev/null) \
            || die "could not extract public key from $key"
        for c in "${certs[@]}"; do
            cert_pub=$(openssl x509 -in "$c" -pubkey -noout 2>/dev/null) || continue
            if [[ $cert_pub == "$key_pub" ]]; then
                cp -- "$c" "$out"
                return 0
            fi
        done
        die "no certificate in $bundle matches the public key of $key"
    fi

    # External signer mode: if there is a single cert, use it directly.
    if ((${#certs[@]} == 1)); then
        cp -- "${certs[0]}" "$out"
        return 0
    fi
    die "$bundle contains ${#certs[@]} certificates; pass --cert pointing to the active leaf certificate when using --signer"
}

cmd_gen_staging() {
    local type=rsa key= cert=$default_cert append=0 force=0
    local cn='Canopa Kernel Signing (STAGING - DO NOT SHIP)'
    while (($# > 0)); do
        case $1 in
            --type) shift; (($# > 0)) || usage; type=$1 ;;
            --key) shift; (($# > 0)) || usage; key=$1 ;;
            --cert) shift; (($# > 0)) || usage; cert=$1 ;;
            --cn) shift; (($# > 0)) || usage; cn=$1 ;;
            --append) append=1 ;;
            --force) force=1 ;;
            -h|--help) usage ;;
            *) die "unknown option for gen-staging: $1" ;;
        esac
        shift
    done

    # ML-DSA hashes the message itself, so it takes no digest option.
    local -a newkey=()
    case $type in
        rsa) newkey=(-newkey rsa:4096 -sha256); key=${key:-$default_staging_key} ;;
        ml-dsa-65) newkey=(-newkey ml-dsa-65); key=${key:-${default_staging_key%.key}-ml-dsa-65.key} ;;
        *) die "unknown key type: $type" ;;
    esac

    if [[ -e $key && $force -eq 0 ]]; then
        die "refusing to overwrite existing key $key (pass --force to replace)"
    fi
    if [[ -e $cert && $append -eq 0 && $force -eq 0 ]]; then
        die "refusing to overwrite existing cert $cert (pass --append to add a rotation key or --force to replace)"
    fi

    mkdir -p -m 700 -- "$(dirname -- "$key")"
    mkdir -p -- "$(dirname -- "$cert")"
    mkdir -p -- "$cache/tmp"
    work=$(mktemp -d "$cache/tmp/kernel-key.XXXXXXXX")

    cat > "$work/x509.conf" <<EOF
[ req ]
distinguished_name = req_distinguished_name
prompt = no
string_mask = utf8only
x509_extensions = myexts

[ req_distinguished_name ]
CN = $cn

[ myexts ]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = codeSigning
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
EOF

    umask 077
    openssl req -new -x509 -noenc "${newkey[@]}" -days 3650 \
        -config "$work/x509.conf" \
        -keyout "$work/staging.key" \
        -out "$work/staging.crt" 2>/dev/null
    chmod 600 -- "$work/staging.key"
    chmod 644 -- "$work/staging.crt"

    openssl x509 -in "$work/staging.crt" -noout -subject -fingerprint -sha256 >&2

    mv -- "$work/staging.key" "$key"
    if [[ $append -eq 1 && -f $cert ]]; then
        cat -- "$work/staging.crt" >> "$cert"
        note "appended certificate to $cert (private key in $key)"
    else
        mv -- "$work/staging.crt" "$cert"
        note "wrote certificate to $cert (private key in $key)"
    fi
}

cmd_sign() {
    local bundle= key=${CANOPA_KERNEL_SIGNING_KEY:-} signer=${CANOPA_KERNEL_SIGNER:-}
    local cert=$default_cert output= repin=0 jobs
    jobs=$(nproc 2>/dev/null || echo 4)

    while (($# > 0)); do
        case $1 in
            --bundle) shift; (($# > 0)) || usage; bundle=$1 ;;
            --key) shift; (($# > 0)) || usage; key=$1 ;;
            --signer) shift; (($# > 0)) || usage; signer=$1 ;;
            --cert) shift; (($# > 0)) || usage; cert=$1 ;;
            --output) shift; (($# > 0)) || usage; output=$1 ;;
            --repin) repin=1 ;;
            --jobs|-j) shift; (($# > 0)) || usage; jobs=$1 ;;
            -h|--help) usage ;;
            *) die "unknown option for sign: $1" ;;
        esac
        shift
    done

    if [[ -n $key && -n $signer ]]; then
        die "pass either --key or --signer, not both"
    fi
    if [[ -z $key && -z $signer ]]; then
        if [[ -f $default_staging_key ]]; then
            key=$default_staging_key
        else
            die "no signing key given; pass --key, --signer, or run 'tools/kernel-sign.sh gen-staging'"
        fi
    fi
    [[ -f $cert ]] || die "certificate not found: $cert"

    local unsigned_recipe=$top/recipes/system/kernel-unsigned/build.kdl
    local signed_recipe=$top/recipes/system/kernel/build.kdl
    [[ -f $unsigned_recipe ]] || die "missing $unsigned_recipe"
    [[ -f $signed_recipe ]] || die "missing $signed_recipe"

    local version release epoch
    version=$(sed -n 's/^    version "\([^"]*\)".*/\1/p' "$unsigned_recipe")
    release=$(sed -n 's/^    test "\$release" = \(.*\)$/\1/p' "$unsigned_recipe")
    epoch=$(sed -n -E 's/^build architecture="[^"]*" epoch=([0-9]+).*/\1/p' "$signed_recipe")
    [[ -n $version && -n $release && -n $epoch ]] \
        || die "could not read version, release, and epoch from kernel recipes"

    # The archive is checked in next to the recipe: it is the one source no
    # URL serves, and the tree must build from a fresh clone.
    local -a stale=()
    if [[ -z $output ]]; then
        output=$top/recipes/system/kernel/kernel-$version-signatures.tar.zst
        mapfile -t stale < <(find "$top/recipes/system/kernel" -maxdepth 1 \
            -name 'kernel-*-signatures.tar.zst' ! -name "${output##*/}")
    fi

    mkdir -p -- "$cache/tmp"
    work=$(mktemp -d "$cache/tmp/kernel-sign.XXXXXXXX")

    # Locate the unsigned kernel tree from either a build bundle or the
    # published repository.
    local unsigned_root
    if [[ -n $bundle ]]; then
        unsigned_root=$bundle/proto/usr/lib/kernel-unsigned/$release
        [[ -d $unsigned_root ]] || die "no unsigned kernel at $unsigned_root"
    else
        note "extracting published system/kernel-unsigned into scratch root"
        "$top/tools/image.sh" --root "$work/root" system/kernel-unsigned >/dev/null
        unsigned_root=$work/root/usr/lib/kernel-unsigned/$release
        [[ -d $unsigned_root ]] || die "installed image lacks $unsigned_root"
    fi

    [[ -f $unsigned_root/vmlinuz ]] || die "missing $unsigned_root/vmlinuz"
    [[ -f $unsigned_root/modules.order ]] || die "missing $unsigned_root/modules.order"

    # Match the active leaf certificate for signing.
    mkdir -p -- "$work/certs" "$work/sigs"
    local leaf_cert=$work/active.crt
    select_matching_cert "$cert" "$key" "$leaf_cert" "$work"

    # Verify the leaf cert is actually embedded in this unsigned kernel build.
    if [[ -f $unsigned_root/trusted-keys.pem ]]; then
        local leaf_fp embedded_match=0 c
        leaf_fp=$(openssl x509 -in "$leaf_cert" -noout -fingerprint -sha256)
        mkdir -p -- "$work/embedded-certs"
        while IFS= read -r c; do
            if [[ $(openssl x509 -in "$c" -noout -fingerprint -sha256) == "$leaf_fp" ]]; then
                embedded_match=1
                break
            fi
        done < <(split_certs "$unsigned_root/trusted-keys.pem" "$work/embedded-certs")
        ((embedded_match == 1)) \
            || die "active signing certificate is not embedded in $unsigned_root/trusted-keys.pem"
    fi

    # 1. Sign vmlinuz (detached PE Authenticode signature).
    note "signing vmlinuz ($release)"
    if [[ -n $signer ]]; then
        CPS_SIGNER_PROTOCOL=1 \
        CPS_SIGNER_CONTEXT=kernel-pe \
        CPS_SIGNER_ALGORITHM=sha256 \
        CPS_SIGNER_CERT=$leaf_cert \
            "$signer" < "$unsigned_root/vmlinuz" > "$work/sigs/vmlinuz.p7s"
    else
        local -a sb_args=(--detached --cert "$leaf_cert" --output "$work/sigs/vmlinuz.p7s")
        if [[ $key == pkcs11:* ]]; then
            sb_args+=(--provider pkcs11)
        fi
        sbsign "${sb_args[@]}" --key "$key" "$unsigned_root/vmlinuz"
    fi
    test -s "$work/sigs/vmlinuz.p7s" || die "empty vmlinuz.p7s signature"

    # Sanity-verify the PE signature round-trip with sbattach + sbverify.
    cp -- "$unsigned_root/vmlinuz" "$work/vmlinuz.verify"
    sbattach --attach "$work/sigs/vmlinuz.p7s" "$work/vmlinuz.verify"
    sbverify --cert "$leaf_cert" "$work/vmlinuz.verify" >/dev/null \
        || die "PE signature verification failed for vmlinuz"

    # 2. Sign every uncompressed stripped .ko module in parallel.
    local mod_count
    mod_count=$(wc -l < "$unsigned_root/modules.order")
    note "signing $mod_count kernel modules ($jobs parallel jobs)"

    # Create output directories upfront so parallel workers never race on mkdir.
    (
        cd -- "$unsigned_root"
        while IFS= read -r mod; do
            [[ -f $mod ]] || die "modules.order lists missing module $mod"
            printf '%s\n' "${mod%/*}"
        done < modules.order | sort -u | while IFS= read -r dir; do
            mkdir -p -- "$work/sigs/$dir"
        done
    )

    if [[ -n $signer ]]; then
        cat > "$work/sign-one.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
mod=$1
CPS_SIGNER_PROTOCOL=1 \
CPS_SIGNER_CONTEXT=kernel-module \
CPS_SIGNER_ALGORITHM=sha512 \
CPS_SIGNER_CERT=$LEAF_CERT \
    "$SIGNER_PROG" < "$UNSIGNED_ROOT/$mod" > "$SIGS_DIR/$mod.p7s"
EOF
    elif [[ $key == pkcs11:* ]]; then
        cat > "$work/sign-one.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
mod=$1
openssl cms -sign -binary -noattr -nocerts -nosmimecap \
    -provider pkcs11 -provider default \
    -md sha512 -signer "$LEAF_CERT" -inkey "$SIGN_KEY" \
    -in "$UNSIGNED_ROOT/$mod" -outform DER -out "$SIGS_DIR/$mod.p7s"
EOF
    else
        cat > "$work/sign-one.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
mod=$1
openssl cms -sign -binary -noattr -nocerts -nosmimecap \
    -md sha512 -signer "$LEAF_CERT" -inkey "$SIGN_KEY" \
    -in "$UNSIGNED_ROOT/$mod" -outform DER -out "$SIGS_DIR/$mod.p7s"
EOF
    fi
    chmod 755 "$work/sign-one.sh"

    UNSIGNED_ROOT=$unsigned_root \
    SIGS_DIR=$work/sigs \
    LEAF_CERT=$leaf_cert \
    SIGN_KEY=$key \
    SIGNER_PROG=$signer \
        xargs -P "$jobs" -I{} "$work/sign-one.sh" {} < "$unsigned_root/modules.order"

    # Verify one signed module cryptographically before packing.
    local sample_mod
    sample_mod=$(head -n 1 "$unsigned_root/modules.order")
    openssl cms -verify -binary -inform DER \
        -in "$work/sigs/$sample_mod.p7s" \
        -content "$unsigned_root/$sample_mod" \
        -certfile "$leaf_cert" -CAfile "$leaf_cert" \
        -purpose any -out /dev/null 2>/dev/null \
        || die "CMS signature verification failed for $sample_mod"

    # 3. Pack deterministically.
    mkdir -p -- "$(dirname -- "$output")"
    tar --sort=name --format=gnu --mtime="@$epoch" --owner=0 --group=0 --numeric-owner \
        -C "$work/sigs" -cf "$work/signatures.tar" .
    zstd -q -19 --no-progress -f -o "$work/signatures.tar.zst" "$work/signatures.tar"
    mv -- "$work/signatures.tar.zst" "$output"
    note "wrote $output ($(stat -c %s "$output") bytes, sha256=$(sha "$output"))"
    if ((${#stale[@]} > 0)); then
        note "removing the previous release's archive: ${stale[*]}"
        rm -f -- "${stale[@]}"
    fi

    if [[ $repin -eq 1 ]]; then
        note "updating pins for recipes/system/kernel"
        "$top/tools/update-pins.sh" recipes/system/kernel
    fi
}

(($# > 0)) || usage
subcmd=$1
shift
case $subcmd in
    gen-staging) cmd_gen_staging "$@" ;;
    sign) cmd_sign "$@" ;;
    -h|--help) usage ;;
    *) die "unknown command: $subcmd" ;;
esac
