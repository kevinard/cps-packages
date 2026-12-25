# Shared helpers for the tools/ scripts. Source it; do not run it.
# shellcheck shell=bash

# The repository root, whatever the caller's working directory.
top=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cache=${CANOPA_CACHE:-${CPS_TREE_CACHE:-$top/.cache}}
arch=$(uname -m)

# The all-zero digest stands for "not pinned yet" in committed recipes: it
# is a valid digest, so every recipe parses, and no real catalog has it.
unpinned=0000000000000000000000000000000000000000000000000000000000000000

die() { printf '%s: %s\n' "${0##*/}" "$*" >&2; exit 1; }
note() { printf '==> %s\n' "$*" >&2; }
sha() { sha256sum -- "$1" | cut -d' ' -f1; }

# The release track this tree builds, named by TRACK on a release/NAME
# branch, or empty on main, which builds the rolling canopa; see
# docs/tracks.md. $canopa_dir is where this tree's canopa lives: repo/,
# bundles/, logs/ and work/. try.sh builds under $try_dir, and builds stage
# their files under $scratch_dir, so a track builds beside rolling.
track=
if [[ -f $top/TRACK ]]; then
    track=$(< "$top/TRACK")
    [[ $track =~ ^[0-9]+$ ]] || die "TRACK must hold a numeric track name, not '$track'"
    canopa_dir=$cache/tracks/$track try_dir=$cache/tracks/$track/try scratch_dir=$cache/tracks/$track/scratch
else
    canopa_dir=$cache/stage2 try_dir=$cache/try scratch_dir=$cache/scratch
fi

# cps build with ARGS, run by the caller's $cps with SCRATCH as TMPDIR. CPS
# stages the toolchain, the outputs and the build's /build, /tmp and /run
# under TMPDIR and sets no limits of its own, so this is the worker's sizing:
# scratch lives on the cache's disk, not in RAM, and each build gets
# CANOPA_BUILD_TIMEOUT (default 12h). SCRATCH is emptied first, in case a
# killed build left files there.
cps_build() {
    local scratch=$1
    shift
    if [[ -e $scratch ]]; then
        chmod -R u+rwx -- "$scratch"
        rm -rf -- "$scratch"
    fi
    mkdir -p -- "$scratch"
    TMPDIR=$scratch timeout "${CANOPA_BUILD_TIMEOUT:-12h}" "$cps" build "$@"
}

# RECIPE prints the key under which the build of a pinned recipe can be
# reused: the recipe, the caller's $cps binary, and CPS_WORKER_CONFIG.
# tools/try.sh records it next to its signed bundle, and tools/build.sh
# --stage self publishes that bundle instead of building it again.
build_key() {
    printf '%s\n' "$(sha "$1")" "$(sha "$cps")" "$(sha "$CPS_WORKER_CONFIG")" | sha256sum | cut -d' ' -f1
}

# The pinned cps binary, built by tools/cps.sh. CPS=PATH overrides it, for
# example to try a cps checkout before bumping cps.pin.
cps_binary() {
    if [[ -n ${CPS:-} ]]; then
        printf '%s\n' "$CPS"
    else
        "$top/tools/cps.sh"
    fi
}

# NAME creates an ML-DSA-65 key pair under .cache/keys on first use and
# prints nothing. The keys are local and throwaway: they sign only this
# machine's repositories.
keypair() {
    local name=$1 keys=$cache/keys
    mkdir -p -m 700 -- "$keys"
    if [[ ! -f $keys/$name.der ]]; then
        openssl genpkey -algorithm ML-DSA-65 -outform DER -out "$keys/$name.der.tmp"
        chmod 600 -- "$keys/$name.der.tmp"
        mv -- "$keys/$name.der.tmp" "$keys/$name.der"
    fi
    if [[ ! -f $keys/$name-public.der ]]; then
        openssl pkey -inform DER -in "$keys/$name.der" -pubout -outform DER -out "$keys/$name-public.der.tmp"
        mv -- "$keys/$name-public.der.tmp" "$keys/$name-public.der"
    fi
}

# REPO prints the path of the newest trust root file under REPO/trust.
newest_trust_root() {
    local repo=$1 path newest= max=0 base version
    for path in "$repo"/trust/*.json; do
        [[ -f $path ]] || continue
        base=${path##*/}
        version=${base%.json}
        if [[ $version =~ ^[1-9][0-9]*$ ]] && ((version > max)); then
            max=$version
            newest=$path
        fi
    done
    [[ -n $newest ]] || die "$repo has no trust root"
    printf '%s\n' "$newest"
}

# REPO PUBLISHER KEY creates a repository with a 1-of-1 trust root on first
# use and copies its newest trust root to .cache/keys/PUBLISHER.trust.json.
repository() {
    local repo=$1 publisher=$2 key=$3
    if [[ ! -d $repo/trust ]]; then
        "$cps" repo trust init --repo "$repo" --publisher "$publisher" --key "$cache/keys/$key.der" >/dev/null
    fi
    cp -- "$(newest_trust_root "$repo")" "$cache/keys/$publisher.trust.json"
}

# RECIPE_DIR DIR NAME WORK prints the path of source NAME of the recipe in
# RECIPE_DIR, for a recipe's sources.sh: from DIR, the recipe directory, or
# .cache/distfiles, or else downloaded from the recipe's first URL for it
# into WORK.
recipe_source() {
    local recipe_dir=$1 dir=$2 name=$3 work=$4 candidate url
    for candidate in "$dir/$name" "$recipe_dir/$name" "$cache/distfiles/$name"; do
        if [[ -f $candidate ]]; then
            printf '%s\n' "$candidate"
            return
        fi
    done
    url=$(awk -v name="$name" '
        $0 ~ "^    source \"" name "\".* \\{$" { inside = 1; next }
        inside && /^    \}$/ { exit }
        inside && /^        url "[^"]*"$/ { split($0, field, "\""); print field[2]; exit }
    ' "$recipe_dir/build.kdl")
    [[ -n $url ]] || die "$recipe_dir/build.kdl: source $name has no URL"
    note "downloading $url"
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
        --max-redirs 10 -o "$work/$name" -- "$url"
    printf '%s\n' "$work/$name"
}

# The quoted KDL string for a value.
kdl_string() {
    local value=$1
    value=${value//\\/\\\\}
    value=${value//\"/\\\"}
    printf '"%s"' "$value"
}
