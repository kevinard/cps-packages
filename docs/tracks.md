# Release tracks

`main` is rolling Canopa: every change lands there and `tools/build.sh`
publishes it to `.cache/stage2/repo`. A release track, such as `2027`, is a
named release that only takes fixes for as long as it is supported. Its
recipes live on the branch `release/NAME`, and its packages in their own
repository, `.cache/tracks/NAME/repo`. The repository's signed catalogs
name the track, so an image follows exactly one track and moves to another
only with `cps publisher set-track` (see CPS's
[docs/publisher/tracks.md](https://github.com/kevinard/cps/blob/main/docs/publisher/tracks.md)).

A track name is numeric, so that its version suffix orders as a revision.

## Mint a track

A track starts from a rolling catalog that main has built completely:

```sh
git switch main
tools/build.sh --stage self --keep-going   # nothing left to build
tools/mint-track.sh 2027
```

`tools/mint-track.sh` refuses while a recipe at `HEAD` is not published as
committed. It starts `.cache/tracks/2027/repo` from canopa's current
catalog with `cps repo branch`, links canopa's bundles there, tags `HEAD`
`track/2027` with the catalog in the tag message, and creates
`release/2027` with a `TRACK` file. It pushes nothing.

The new track publishes the same packages under the same package IDs as
the rolling catalog it started from: nothing is rebuilt, and a host that
moves between the two installs nothing.

## Build a track

The tools read `TRACK` to find the track, so build from a worktree of the
release branch. The worktree shares the main checkout's `.cache`, which
holds canopa, the keys, the sources and the track's repository:

```sh
git worktree add ../cps-packages-2027 release/2027
cd ../cps-packages-2027
export CANOPA_CACHE=$HOME/projects/cps-packages/.cache
tools/build.sh --stage self --keep-going
tools/try.sh system/openssl
tools/image.sh
```

A track builds only with `--stage self`, from its own catalog. Its logs,
bundles and try builds are under `.cache/tracks/NAME/`, so it can build
while rolling builds.

## Change a recipe on a track

A release branch takes fixes only: cherry-picks from main, or a backport
patch when main has moved to a newer upstream version. Record the backport
in the recipe's `NOTES.md`.

Every change on a track appends `.NAME.N` to the revision, so a track never
takes a package ID that rolling publishes:

| Branch | Revisions |
| --- | --- |
| `main` | `1.4.0-2`, then `1.4.0-3` |
| `release/2027` | `1.4.0-2` (from the mint), then `1.4.0-2.2027.1`, `1.4.0-2.2027.2` |

`python3 tools/stage.py bump` adds or increments the suffix on a release
branch. A cherry-pick brings main's version along: set the version back to
the track's before you bump it. `tools/check.sh` fails when a recipe changed
since `track/NAME` lacks the suffix, and on main when any recipe has one.

## Newest first

A host that moves from a track to rolling, or to a newer track, must not
downgrade. So a change lands in every newer track before an older one, as
Debian requires a fix in unstable before stable:

- A cherry-pick from main already has a higher revision there.
- When main is on a newer upstream version, it is higher anyway.
- A change only the track needs still bumps the revision on main, so main
  stays ahead.
- A fix for 2027 also goes to 2029 when 2029 ships the same version.

Before a track builds a recipe, `tools/build.sh` checks that rolling and
every track minted after it publish each of its packages at a higher
version, or not at all, and fails the recipe otherwise. Publish the main
bump first.

## End a track

When a track's support ends, its last catalog names the track hosts should
move to. Everything later published to the repository keeps that notice,
and `cps upgrade --check` and `cps status` show it:

```sh
repo=$CANOPA_CACHE/tracks/2027/repo
cps repo end-of-life --repo "$repo" --key "$CANOPA_CACHE/keys/canopa.der" \
    --base "$(cat "$repo/current")" --successor 2029
```
