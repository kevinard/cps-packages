#!/usr/bin/env bash
# Cut over a local stage 2 ("canopa") repository from Ed25519 to ML-DSA-65
# without rebuilding published packages:
#
#   1. Rotate the canopa trust root (root and catalog keys) to a fresh
#      ML-DSA-65 key, cross-signed by the retiring Ed25519 key and the new
#      ML-DSA-65 key.
#   2. Re-sign the current catalog under the new trust root so existing
#      catalog shards, manifests, blobs, and attestations are reused as-is.
#   3. Archive the retiring Ed25519 builder public key alongside the repository
#      (so historical Ed25519 build attestations remain verifiable) and switch
#      the active builder key to a fresh ML-DSA-65 key for new builds.
#
# usage: [CANOPA_CACHE=DIR] [CPS=PATH] tools/cutover-pqc.sh [--verify-objects]
set -euo pipefail
umask 022
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"

verify_objects=false
case $# in
    0) ;;
    1) [[ $1 == --verify-objects ]] || die 'usage: [CANOPA_CACHE=DIR] [CPS=PATH] tools/cutover-pqc.sh [--verify-objects]'; verify_objects=true ;;
    *) die 'usage: [CANOPA_CACHE=DIR] [CPS=PATH] tools/cutover-pqc.sh [--verify-objects]' ;;
esac

if [[ $cache == "$top/.cache" ]] && ps -eo args | grep -q '^bash tools/build.sh'; then
    die 'a build is running; wait for it to finish before cutting over keys'
fi

cps=$(cps_binary)
keys=$cache/keys
stage2=$cache/stage2
repo=$stage2/repo
[[ -f $repo/current && -d $repo/trust ]] || die "no published repository at $repo"
[[ -f $keys/canopa.der && -f $keys/builder.der && -f $keys/builder-public.der ]] \
    || die "missing expected keys under $keys"

tmp=$(mktemp -d "$keys/.cutover.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT

# Generate a fresh ML-DSA-65 key pair inside $tmp.
gen_pqc_key() {
    local prefix=$1
    openssl genpkey -algorithm ML-DSA-65 -outform DER -out "$tmp/$prefix.der"
    chmod 600 -- "$tmp/$prefix.der"
    openssl pkey -inform DER -in "$tmp/$prefix.der" -pubout -outform DER -out "$tmp/$prefix-public.der"
}

exec {publish_lock_fd}> "$stage2/publish.lock"
flock "$publish_lock_fd"

trust_info=$("$cps" repo trust show "$repo")
if grep -q '(ed25519)' <<< "$trust_info"; then
    note 'rotating canopa publisher and catalog keys from Ed25519 to ML-DSA-65'
    gen_pqc_key canopa
    old_catalog=$(cat -- "$repo/current")
    "$cps" repo trust rotate --repo "$repo" \
        --root-key "$tmp/canopa-public.der" \
        --catalog-key "$tmp/canopa-public.der" \
        --key "$keys/canopa.der" \
        --key "$tmp/canopa.der" >/dev/null
    "$cps" repo resign --repo "$repo" \
        --key "$tmp/canopa.der" \
        --base "$old_catalog" >/dev/null
    if [[ ! -f $keys/canopa-ed25519.der ]]; then
        mv -- "$keys/canopa.der" "$keys/canopa-ed25519.der"
        [[ ! -f $keys/canopa-public.der ]] || mv -- "$keys/canopa-public.der" "$keys/canopa-ed25519-public.der"
    fi
    mv -- "$tmp/canopa.der" "$keys/canopa.der"
    mv -- "$tmp/canopa-public.der" "$keys/canopa-public.der"
    newest=$(newest_trust_root "$repo")
    cp -- "$newest" "$keys/canopa.trust.json"
    note "rotated trust root to ${newest#"$cache"/} and re-signed catalog $(cat -- "$repo/current")"
else
    newest=$(newest_trust_root "$repo")
    cp -- "$newest" "$keys/canopa.trust.json"
    note "canopa trust root is already ML-DSA-65 (${newest#"$cache"/})"
fi

builder_pub_size=$(stat -c %s -- "$keys/builder-public.der")
if ((builder_pub_size == 44)); then
    note 'rotating builder key from Ed25519 to ML-DSA-65 (keeping Ed25519 public key for historical attestations)'
    gen_pqc_key builder
    if [[ ! -f $keys/builder-ed25519.der ]]; then
        mv -- "$keys/builder.der" "$keys/builder-ed25519.der"
        mv -- "$keys/builder-public.der" "$keys/builder-ed25519-public.der"
    fi
    cp -- "$keys/builder-ed25519-public.der" "$repo/builder-ed25519-public.der"
    mv -- "$tmp/builder.der" "$keys/builder.der"
    mv -- "$tmp/builder-public.der" "$keys/builder-public.der"
    cp -- "$keys/builder-public.der" "$repo/builder-public.der"
elif ((builder_pub_size == 1974)); then
    note 'builder key is already ML-DSA-65'
else
    die "unexpected builder public key size: $builder_pub_size bytes"
fi

# Write a build-trust policy covering both the active ML-DSA-65 builder key and
# any archived Ed25519 builder key so historical attestations stay verifiable.
{
    printf 'schema-version 1 kind="build-trust"\n'
    printf 'build-trust minimum-builders=1 {\n'
    printf '    builder-key "builder-public.der"\n'
    if [[ -f $keys/builder-ed25519-public.der ]]; then
        printf '    builder-key "builder-ed25519-public.der"\n'
    fi
    printf '}\n'
} > "$keys/build-trust.kdl"

exec {publish_lock_fd}>&-

note 'verifying rotated catalog and trust root'
"$cps" repo withdrawals --repo "$repo" --trust-root "$keys/canopa.trust.json" >/dev/null
if $verify_objects; then
    note 'verifying all repository objects (--verify-objects)'
    "$cps" repo verify --repo "$repo" --trust-root "$keys/canopa.trust.json"
fi
"$cps" repo trust show "$keys/canopa.trust.json"
