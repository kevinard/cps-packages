#!/usr/bin/env bash
# Build the recipe tree in stages into local, signed repositories; see
# docs/bootstrap.md:
#
#   stage 0  stage0/seed.sh copies the host toolchain     -> publisher "seed"
#   stage 1  the staged recipes, toolchains from bootstrap, seed -> publisher "bootstrap"
#   stage 2  the staged recipes, toolchains from canopa, bootstrap -> publisher "canopa"
#   check    the staged recipes, toolchains from canopa only, compared with stage 2
#   self     after the check: new and changed recipes, toolchains from
#            canopa only -> publisher "canopa"
#
# On a release branch, whose TRACK file names the track, only self runs: it
# publishes to the track's repository, .cache/tracks/NAME/repo, which
# tools/mint-track.sh started from a canopa catalog. Before a track builds
# a recipe, rolling and every newer track must publish its packages at
# higher versions; see docs/tracks.md.
#
# usage: tools/build.sh [--stage 1|2|check|self] [--all] [--keep-going]
#                       [--bump-stale] [--check-reproducible] [--reseed]
#                       [--rebootstrap] [CATEGORY/NAME...]
#
# Without --stage, stage 1, stage 2, and the check run in turn, and a stage
# with failures stops the run. The earlier stages exist only to reach a
# canopa that builds itself, so they build only the staged recipes: those
# listed in staged-recipes.txt, with everything they need. Named recipes, with everything they need, replace
# that set; --all stages every recipe. Each stage builds them in
# `cps recipe order`; recipes that are templates (*.in) are skipped.
#
# A check of the whole staged set that passes marks canopa independent
# (.cache/stage2/independent). From then on --stage self builds new and
# changed recipes, by default all of them, from canopa alone; stages 1 and
# 2 refuse to run, and the seed and stage 1 can be deleted.
#
#   --stage S      run only stage 1, stage 2, the check, or self
#   --all          stage every recipe, not only the staged ones
#   --keep-going   build the remaining recipes of a stage after a failure
#   --bump-stale   bump the revision of stale recipes in recipes/ and rebuild
#                  them (see below) instead of failing
#   --check-reproducible
#                  build each published recipe twice synchronously before
#                  signing (default: single-run signed build; verify later
#                  with `cps repo reproducibility`)
#   --reseed       rebuild the stage0 seed. Its catalog changes, so every
#                  stage starts over.
#   --rebootstrap  start over after canopa became independent: discard
#                  stage 1, stage 2 (canopa itself), and the check
#
# Each stage takes its toolchains from its own repository first, once that
# has a catalog, then from the previous stage's. After each build the
# attestation must show every ordinary toolchain request resolved from the
# stage's own publisher, and in stage 2 no bootstrap request may be absent.
# A stage is derived from the previous stage's final catalog: when that
# catalog changes, the stage is discarded and starts over.
#
# A published version is immutable, so a recipe is rebuilt only when it
# changes or, in self, is stale: it was built without a bootstrap request
# that canopa now has. A new version of a package in its toolchain does not
# make it stale; the check finds the packages whose content depends on one.
# A stale recipe needs a new revision; --bump-stale makes it in recipes/,
# where it is to be committed.
#
# Outputs, all under the git-ignored .cache/:
#   keys/        throwaway seed, bootstrap, canopa, and builder keys
#   stage0/repo  the seed repository (publisher "seed")
#   stage1/      repo/ (publisher "bootstrap"), bundles/, logs/, and work/
#   stage2/      the same for publisher "canopa"; tools/image.sh installs it
#   check/       bundles/ and logs/ of the check, which publishes nothing
#   sources/     the content-addressed source cache, shared by the stages
#   tracks/NAME/ the same for a release track
#
# work/recipes is the staged recipe tree that a stage builds. It differs from
# recipes/ only in its publishers: the package templates name the stage's
# publisher, and each toolchain pins the stage's catalogs on this machine.
#
# Environment: CPS (cps binary), CANOPA_DISTFILES (colon-separated
# directories of already downloaded sources to use before the recipe URLs),
# STAGE0_EXTRA_ROOTS (see stage0/seed.sh), CPS_WORKER_CONFIG (the worker's
# build environment), CANOPA_BUILD_TIMEOUT (see cps_build in lib.sh), and
# CANOPA_CACHE (.cache by default; a release worktree shares the main
# checkout's).
set -euo pipefail
umask 022
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"

reseed=false
rebootstrap=false
keep_going=false
bump_stale=false
check_reproducible=false
everything=()
stages=(1 2 check)
selected=()
while (($#)); do
    case $1 in
        --all) everything=(--all) ;;
        --bump-stale) bump_stale=true ;;
        --check-reproducible) check_reproducible=true ;;
        --rebootstrap) rebootstrap=true ;;
        --stage)
            [[ ${2:-} == @(1|2|check|self) ]] || die '--stage takes 1, 2, check, or self'
            stages=("$2")
            shift
            ;;
        --reseed) reseed=true ;;
        --keep-going) keep_going=true ;;
        -*) die "unknown option $1" ;;
        *) selected+=("${1%/}") ;;
    esac
    shift
done
[[ $(id -u) != 0 ]] || die 'cps build refuses to run as root; run this as an ordinary user'
if [[ -n $track ]]; then
    # Without --stage, stages holds the default, which becomes self.
    [[ ${stages[*]} == self || ${stages[*]} == '1 2 check' ]] && ! $reseed && ! $rebootstrap \
        || die "track $track builds only with --stage self"
    stages=(self)
    [[ -f $canopa_dir/repo/current ]] \
        || die "track $track has no repository at $canopa_dir/repo; mint it with tools/mint-track.sh, and share the main checkout's .cache with CANOPA_CACHE"
fi

cps=$(cps_binary)
export CPS=$cps
export CPS_WORKER_CONFIG=${CPS_WORKER_CONFIG:-$top/tools/bootstrap-worker.kdl}
keys=$cache/keys
# Once canopa builds itself, rerunning the earlier stages would replace it.
independent=$cache/stage2/independent
early=false
[[ " ${stages[*]} " != *" 1 "* && " ${stages[*]} " != *" 2 "* ]] || early=true
if [[ -f $independent ]] && ($early || $reseed); then
    $rebootstrap || die "canopa builds itself since $(cat "$independent"); build with --stage self, or start over with --rebootstrap, which discards canopa"
    note 'starting over: discarding stage 1, stage 2 (canopa), and the check'
    rm -rf -- "$cache/stage1" "$cache/stage2" "$cache/check"
fi
if [[ -z $track && " ${stages[*]} " == *" self "* && ! -f $independent ]]; then
    die '--stage self needs canopa to build itself first: run the stages and the check'
fi
# Only stage 1 reads the seed.
if $reseed; then
    "$top/stage0/seed.sh" --force
elif [[ " ${stages[*]} " == *" 1 "* ]]; then
    "$top/stage0/seed.sh"
fi
keypair builder
mkdir -p -- "$cache/sources"
# The repositories that must stay ahead of this track: rolling's, then those
# of the tracks minted after it, in the order of their track/NAME tags.
newer=()
if [[ -n $track ]]; then
    git -C "$top" rev-parse -q --verify "refs/tags/track/$track" > /dev/null \
        || die "no tag track/$track; fetch the tags"
    newer=("$cache/stage2/repo")
    while IFS= read -r name_; do
        newer+=("$cache/tracks/$name_/repo")
    done < <(git -C "$top" for-each-ref --sort=creatordate --format='%(refname:lstrip=3)' refs/tags/track/ \
        | sed -n "/^$track\$/,\$p" | tail -n +2)
fi

# The pinned source names of a recipe.
source_names() {
    sed -n 's/^    source "\([^"]*\)".*/\1/p' "$1"
}

# The catalog digest of a repository, or nothing before its first publication.
catalog() {
    [[ -f $1/current ]] && cat -- "$1/current"
    return 0
}

# The repository of a publisher.
location() {
    case $1 in
        seed) printf '%s\n' "$cache/stage0/repo" ;;
        bootstrap) printf '%s\n' "$cache/stage1/repo" ;;
        canopa) printf '%s\n' "$canopa_dir/repo" ;;
        *) die "unknown publisher $1" ;;
    esac
}

# STAGE sets the stage's variables: its publisher, the publishers its
# toolchains read in order, its directory, and the catalog it derives from.
stage_vars() {
    stage=$1
    case $stage in
        1) publisher=bootstrap previous=seed dir=$cache/stage1 ;;
        2) publisher=canopa previous=bootstrap dir=$cache/stage2 ;;
        check) publisher=canopa previous=canopa dir=$cache/check ;;
        self) publisher=canopa previous=canopa dir=$canopa_dir ;;
    esac
    repo=$(location "$publisher")
    previous_catalog=$(catalog "$(location "$previous")")
    [[ -n $previous_catalog ]] || die "stage $stage needs a published $previous repository; run the previous stage first"
    work=$dir/work/recipes
    policy=$repo/publish-policy.kdl
}

# Create the stage's repository, keys, and publish policy, discarding the
# stage when the catalog it derives from has changed.
stage_init() {
    if [[ $stage == self ]]; then
        mkdir -p -- "$dir/bundles" "$dir/logs" "$dir/work"
        return 0
    fi
    if [[ -f $dir/previous && $(cat "$dir/previous") != "$previous_catalog" ]]; then
        note "the $previous catalog changed; stage $stage starts over"
        rm -rf -- "$dir"
        [[ $stage == check ]] || rm -rf -- "$repo"
    fi
    mkdir -p -- "$dir/bundles" "$dir/logs" "$dir/work"
    printf '%s\n' "$previous_catalog" > "$dir/previous"
    [[ $stage != check ]] || return 0
    keypair "$publisher"
    repository "$repo" "$publisher" "$publisher"
    cp -- "$keys/builder-public.der" "$repo/builder-public.der"
    if [[ ! -f $policy ]]; then
        # The local repository approves what this machine just built. A real
        # publisher reviews each recipe digest independently; see
        # docs/bootstrap.md.
        cat > "$policy" <<POLICY
schema-version 1 kind="publish-policy"
publisher "$publisher" archive-build-inputs=#true require-source-archives=#true {
    builder-key "builder-public.der"
}
POLICY
    fi
}

# PATH gives every package template under PATH in the staged tree the
# stage's publisher and repins the recipes there.
stage_publisher() {
    local staged=()
    [[ $publisher != canopa ]] || return 0
    grep -rlZ --include='*.kdl' --include='*.kdl.in' '^schema-version 1 kind="package-manifest"' "$1" |
        xargs -0 -r sed -i -E "s/^(package \"[^\"]+\") publisher=\"canopa\"/\1 publisher=\"$publisher\"/"
    mapfile -d '' -t staged < <(find "$1" -type f \( -name build.kdl -o -name build.kdl.in \) -print0)
    "$cps" recipe repin --manifests "${staged[@]}" > /dev/null
}

# Copy recipes/ to the staged tree.
stage_tree() {
    rm -rf -- "$work"
    cp -a -- "$top/recipes" "$work"
    stage_publisher "$work"
}

# DIR copies one recipe again, after its revision was bumped.
stage_recipe() {
    rm -rf -- "${work:?}/$1"
    cp -a -- "$top/recipes/$1" "$work/$1"
    stage_publisher "$work/$1"
}

# RECIPE prints the publishers its toolchain reads now: the stage's own
# once it has a catalog, then the previous stage's.
toolchain_publishers() {
    case $stage in
        check | self) printf 'canopa\n' ;;
        *)
            [[ -z $(catalog "$repo") ]] || printf '%s\n' "$publisher"
            printf '%s\n' "$previous"
            ;;
    esac
}

# RECIPE PUBLISHER... replaces the toolchain's publisher pins with the
# given publishers, still unpinned, and repins them to this machine's
# catalogs and trust roots.
pin_toolchain() {
    local recipe=$1 pins=() name
    shift
    awk -v publishers="$*" -v zero="$unpinned" '
        /^        publisher "[^"]*" catalog-sha256=/ { next }
        { print }
        /^    toolchain solver="sat-v2" \{$/ {
            n = split(publishers, names, " ")
            for (i = 1; i <= n; i++)
                printf "        publisher \"%s\" catalog-sha256=\"%s\" key-sha256=\"%s\"\n", names[i], zero, zero
        }' "$recipe" > "$recipe.tmp"
    mv -- "$recipe.tmp" "$recipe"
    for name; do
        pins+=(--toolchain-catalog "$name=$(catalog "$(location "$name")")"
            --trust-root "$keys/$name.trust.json")
    done
    "$cps" recipe repin "${pins[@]}" "$recipe" > /dev/null
}

# PUBLISHER... writes the worker's toolchain configuration for exactly
# these publishers, which cps build requires, and prints its path.
toolchain_config() {
    local config=$dir/work/toolchain-$(printf '%s ' "$@" | sha256sum | cut -c1-16).kdl name
    {
        printf 'schema-version 1 kind="toolchain-config"\n'
        for name; do
            printf 'publisher "%s" {\n    repository %s\n    trust-root %s\n}\n' "$name" \
                "$(kdl_string "$(location "$name")")" "$(kdl_string "$keys/$name.trust.json")"
        done
    } > "$config"
    printf '%s\n' "$config"
}

# NAME VERSION SHA256 approves the recipe digest for one package version in
# the publish policy, replacing an earlier approval of the same version.
approve() {
    local name=$1 version=$2 recipe_sha=$3
    sed -i "\\|^    approve \"$name\" version=\"$version\" |d" "$policy"
    sed -i "\$i\\    approve \"$name\" version=\"$version\" sha256=\"$recipe_sha\"" "$policy"
}

# Fetch the sources of build_one's recipe and build it into $next. It runs
# inside build_one and uses its locals.
build_bundle() {
    note "stage $stage: building $dir_ (log: ${log#"$top"/})"
    : > "$log"
    # Sources: files next to the recipe, then CANOPA_DISTFILES, then files a
    # recipe's sources.sh generates, then the recipe URLs.
    staging=$(mktemp -d "$dir/work/.sources.XXXXXXXX")
    local name_ source_dir
    while IFS= read -r name_; do
        if [[ -f $top/recipes/$dir_/$name_ ]]; then
            cp -- "$top/recipes/$dir_/$name_" "$staging/"
            continue
        fi
        IFS=: read -r -a dist <<< "${CANOPA_DISTFILES:-}"
        for source_dir in "${dist[@]}"; do
            if [[ -n $source_dir && -f $source_dir/$name_ ]]; then
                cp --reflink=auto -- "$source_dir/$name_" "$staging/"
                break
            fi
        done
    done < <(source_names "$recipe")
    if [[ -x $top/recipes/$dir_/sources.sh ]]; then
        "$top/recipes/$dir_/sources.sh" "$staging" >> "$log" 2>&1
    fi
    if ! "$cps" source fetch --from "$staging" --cache "$cache/sources" "$recipe" >> "$log" 2>&1; then
        rm -rf -- "$staging"
        note "source fetch failed for $dir_; see $log"
        return 1
    fi
    rm -rf -- "$staging"
    rm -rf -- "$next"
    # Publishing stages build once and sign a provenance attestation by default;
    # --check-reproducible runs a second sandbox build synchronously before
    # signing. The check stage compares against stage 2 and publishes nothing.
    local signing=()
    if [[ $stage != check ]]; then
        signing=(--key "$keys/builder.der")
        ! $check_reproducible || signing=(--check-reproducible "${signing[@]}")
    fi
    if ! cps_build "$scratch_dir/build" --toolchain-config "$(toolchain_config "${publishers[@]}")" --source-cache "$cache/sources" \
        --output "$next" "${signing[@]}" "$recipe" >> "$log" 2>&1; then
        note "build failed for $dir_; last lines of $log:"
        tail -n 25 -- "$log" >&2
        return 1
    fi
}

build_one() {
    local recipe=$1 rel=$2 dir_=${2%/*} bundle next log staging sha recipe_sha input_sha manifest name version
    local publishers=()
    bundle=$dir/bundles/${dir_//\//-}
    # The new build goes to $next and replaces $bundle and its markers only
    # once it is published (or, in the check, built). A failed rebuild keeps
    # the record of the version that is published.
    next=$bundle.next
    log=$dir/logs/${dir_//\//-}.log
    if ! "$cps" recipe repin --check --manifests --local-sources "$recipe" > /dev/null; then
        return 1
    fi
    # A published version keeps its exact catalog pins. Advancing this
    # stage's catalog, even with a new version of a package that its
    # toolchain used, must not rebuild the same version with a different
    # signed attestation.
    recipe_sha=$(sha "$recipe")
    input_sha=$(printf '%s\n%s\n' "$recipe_sha" "$previous_catalog" | sha256sum | cut -d' ' -f1)
    # From canopa alone, a published recipe is up to date until it changes
    # or is stale; in a stage, until it or the previous stage changes.
    local fresh=false
    if [[ $stage != self && -d $bundle && -f $bundle.inputs && $(cat "$bundle.inputs") == "$input_sha" ]] \
        && { [[ $stage == check ]] || [[ -f $bundle.published ]]; }; then
        if [[ $stage == check ]]; then
            up_to_date+=("$dir_")
            compare_one "$bundle" "$dir_"
            return 0
        fi
        fresh=true
    fi
    [[ $stage != self || ! -f $bundle.published || ! -f $bundle.recipe ]] \
        || [[ $(cat "$bundle.recipe") != "$recipe_sha" ]] || fresh=true
    if $fresh; then
        local reasons=
        [[ $stage != self ]] || reasons=$(python3 "$top/tools/stage.py" stale "$bundle" "$dir/bundles")
        if [[ -z $reasons ]]; then
            up_to_date+=("$dir_")
            return 0
        fi
        if ! $bump_stale; then
            note "stage $stage: $dir_ is stale ($(paste -sd ';' <<< "$reasons" | sed 's/;/; /g')); bump its revision or use --bump-stale"
            stale+=("$dir_")
            return 1
        fi
        version=$(python3 "$top/tools/stage.py" bump "$top/recipes/$dir_/build.kdl") || return 1
        note "stage $stage: $dir_ is stale ($(paste -sd ';' <<< "$reasons" | sed 's/;/; /g')); bumped it to $version"
        bumped+=("$dir_")
        stage_recipe "$dir_"
        recipe_sha=$(sha "$recipe")
        input_sha=$(printf '%s\n%s\n' "$recipe_sha" "$previous_catalog" | sha256sum | cut -d' ' -f1)
    fi
    # A track publishes nothing that rolling or a newer track has not
    # already superseded, so moving a host to one never downgrades it.
    if [[ -n $track ]] && ! python3 "$top/tools/stage.py" newest-first "$recipe" "${newer[@]}"; then
        note "stage $stage: publish a higher version of $dir_ in rolling and every newer track first (docs/tracks.md)"
        return 1
    fi
    mapfile -t publishers < <(toolchain_publishers)
    if ! pin_toolchain "$recipe" "${publishers[@]}"; then
        return 1
    fi
    # tools/try.sh may already have built and signed exactly this pinned
    # recipe with the same cps and worker configuration; publish that build.
    local try=$try_dir/${dir_//\//-}
    if [[ $stage == self ]] && ! $check_reproducible && [[ -f $try/bundle.key ]] \
        && [[ $(cat "$try/bundle.key") == "$(build_key "$recipe")" ]]; then
        note "stage $stage: adopting the tools/try.sh build of $dir_"
        cp -- "$try/build.log" "$log"
        rm -rf -- "$next"
        mv -- "$try/bundle" "$next"
        rm -f -- "$try/bundle.key"
    elif ! build_bundle; then
        return 1
    fi
    built+=("$dir_")
    # The bundle's recipe is the one CPS built and signed: the staged recipe
    # with the worker's environment added. Publication approves that one.
    sha=$(sha "$next/build.kdl")
    # Packages never ship files under /var; see CONTRIBUTING.md.
    if grep -rqE '^ *(file|dir|symlink|hardlink) "var(/|")' "$next/manifests"; then
        grep -rnE '^ *(file|dir|symlink|hardlink) "var(/|")' "$next/manifests" >&2
        note "$dir_ ships paths under /var"
        return 1
    fi
    if [[ $stage == check ]]; then
        replace_bundle "$bundle"
        printf '%s\n' "$input_sha" > "$bundle.inputs"
        compare_one "$bundle" "$dir_"
        return 0
    fi
    # Stage 1 starts without some packages, and so may self, until canopa
    # publishes a draft that another one takes an earlier build of.
    local complete=(--complete) absent
    [[ $stage != @(1|self) ]] || complete=()
    if ! absent=$(python3 "$top/tools/stage.py" attestation "$next" "$publisher" "${complete[@]}" 2>> "$log"); then
        note "stage $stage: $dir_ did not build from this stage's packages; see $log"
        tail -n 5 -- "$log" >&2
        return 1
    fi
    [[ $stage != self || -z $absent ]] || without+=("$dir_ ($(paste -sd ' ' <<< "$absent"))")
    # Independently staged builds may finish together. Keep policy edits and
    # publication under one lock so approvals cannot overwrite each other.
    local publish_lock_fd
    exec {publish_lock_fd}> "$dir/publish.lock" || return 1
    flock "$publish_lock_fd" || { exec {publish_lock_fd}>&-; return 1; }
    while IFS= read -r -d '' manifest; do
        name=$(sed -n '2s/^package "\([^"]*\)".*/\1/p' "$manifest")
        version=$(sed -n '2s/^package .* version="\([^"]*\)".*/\1/p' "$manifest")
        [[ -n $name && -n $version ]] || die "cannot read the package of $manifest"
        approve "$name" "$version" "$sha"
    done < <(find "$next/manifests" -name '*.kdl' -print0)
    if ! "$cps" publish bundle --repo "$repo" --key "$keys/$publisher.der" \
        --builder-key "$keys/builder-public.der" --recipe-sha256 "$sha" \
        --source-cache "$cache/sources" "$next" >> "$log" 2>&1; then
        exec {publish_lock_fd}>&-
        note "publication failed for $dir_; last lines of $log:"
        tail -n 15 -- "$log" >&2
        return 1
    fi
    exec {publish_lock_fd}>&-
    replace_bundle "$bundle"
    printf '%s\n' "$sha" > "$bundle.published"
    printf '%s\n' "$input_sha" > "$bundle.inputs"
    printf '%s\n' "$recipe_sha" > "$bundle.recipe"
    python3 "$top/tools/stage.py" published "$dir/bundles"
    published+=("$dir_")
}

# BUNDLE replaces the bundle and its markers with the new build, BUNDLE.next.
replace_bundle() {
    rm -rf -- "$1" "$1.published" "$1.inputs" "$1.recipe"
    mv -- "$1.next" "$1"
}

# BUNDLE DIR compares a check build with the stage-2 build of its recipe.
compare_one() {
    local bundle=$1 dir_=$2 log
    log=$dir/logs/${dir_//\//-}.compare
    if python3 "$top/tools/stage.py" compare "$bundle" "$cache/stage2/bundles/${dir_//\//-}" 2> "$log"; then
        identical+=("$dir_")
        rm -f -- "$log"
    else
        different+=("$dir_")
    fi
}

summary() {
    local label=$1
    shift
    (($#)) && printf '%-11s %s\n' "$label" "$*"
    return 0
}

run_stage() {
    local recipe rel dir_ order_file order=()
    stage_vars "$1"
    stage_init
    if [[ $stage == check ]]; then
        note 'check: rebuilding every recipe from canopa alone'
    elif [[ $stage == self ]]; then
        note "self: building new and changed recipes from canopa alone${track:+ for track $track}"
    else
        note "stage $stage: publishing as $publisher, toolchains from $publisher, then $previous"
    fi
    stage_tree
    [[ $stage == check ]] || python3 "$top/tools/stage.py" published "$dir/bundles"
    # The staged recipes; self builds every recipe unless some are named.
    local scope=("${everything[@]}")
    [[ $stage != self ]] || scope=(--all)
    order_file=$(mktemp "$dir/.recipe-order.XXXXXXXX")
    "$cps" recipe order --json "$work" > "$order_file"
    mapfile -t order < <(python3 "$top/tools/stage.py" plan "$order_file" "$work" "${scope[@]}" "${selected[@]}")
    rm -f -- "$order_file"
    ((${#order[@]})) || die "stage $stage has no recipes to build"
    built=() published=() up_to_date=() failed=() skipped=() identical=() different=()
    stale=() bumped=() without=()
    for recipe in "${order[@]}"; do
        rel=${recipe#"$work"/}
        dir_=${rel%/*}
        if [[ $recipe == *.in ]]; then
            skipped+=("$dir_ (template)")
            continue
        fi
        if ! build_one "$recipe" "$rel"; then
            failed+=("$dir_")
            $keep_going || break
        fi
    done
    printf '\nstage %s\n' "$stage"
    summary published: "${published[@]}"
    summary up-to-date: "${up_to_date[@]}"
    summary skipped: "${skipped[@]}"
    summary identical: "${identical[@]}"
    summary different: "${different[@]}"
    summary stale: "${stale[@]}"
    summary bumped: "${bumped[@]}"
    summary without: "${without[@]}"
    summary failed: "${failed[@]}"
    ((${#bumped[@]} == 0)) || note "commit the bumped revisions in recipes/"
    ((${#without[@]} == 0)) || note 'packages built without a bootstrap request become stale once canopa has it'
    if [[ $stage != check && -f $repo/current ]]; then
        printf 'repository  %s (%s catalog %s)\n' "${repo#"$top"/}" "$publisher" "$(cat "$repo/current")"
    fi
    if [[ $stage == check ]] && ((${#different[@]})); then
        note "differences are listed in ${dir#"$top"/}/logs/*.compare"
    elif [[ $stage == check ]] && ((${#failed[@]} == 0 && ${#selected[@]} == 0)); then
        date -u +%Y-%m-%dT%H:%M:%SZ > "$independent"
        note 'canopa builds itself: every staged recipe reproduced its stage-2 packages'
        note 'build new and changed recipes with --stage self; .cache/stage0 and .cache/stage1 can be deleted'
    fi
    ((${#failed[@]} == 0 && ${#different[@]} == 0))
}

for stage_ in "${stages[@]}"; do
    run_stage "$stage_" || exit 1
done
