# Working in cps-packages

Canopa OS's build recipes, built and published with
[CPS](https://github.com/kevinard/cps). Read [README.md](README.md) for the
layout and [CONTRIBUTING.md](CONTRIBUTING.md) for the recipe rules; this
file covers how to work here without breaking a build or a published
package.

This repository is configured by [repo.kdl](repo.kdl). Day-to-day commands
use [canopa-tools](https://github.com/kevinard/canopa-tools), run with
`tools/canopa-tools.sh`, while `tools/build.sh` handles the initial `stage0` → `stage1` → `stage2` → check
bootstrap.

## Before changing a recipe

- Read its `NOTES.md` first. It records why the recipe is the way it is:
  the source, each patch, build and test choices, workarounds. Update it in
  the same change, and keep the reasoning there rather than in long
  `build.kdl` comments.
- Fix packaging problems in this tree: the script, the toolchain, a patch,
  a `build/` metapackage. CPS is the mechanism and carries no knowledge of
  how Canopa's packages build. Propose a CPS change only for a sandbox
  limit no recipe can work around, and ask the maintainer first.
- Every byte of `build.kdl` is hashed into the build attestation, comments
  and URLs included, and so are the manifests and patches it pins.
  `NOTES.md` is not.

## Published versions are immutable

A published version (listed in `.cache/rolling/published.tsv`, or
`.cache/stage2/published.tsv` from bootstrap) cannot
change. Before you change the `build.kdl`, a manifest or a patch of a
published version, bump its revision once:

```sh
tools/canopa-tools.sh bump recipes/CATEGORY/NAME
```

Without the bump the next build rebuilds it and fails with "already has a
different build attestation". An unpublished version needs no bump.

A checkout with a `TRACK` file is a release branch (docs/tracks.md):
`canopa-tools bump` adds the track suffix there, builds use `.cache/tracks/NAME/`
instead of `.cache/rolling`, and a worktree shares the main checkout's cache
through `CPS_TREE_CACHE` (or `--cache`). A fix lands on main first.

`tools/build.sh` copies `recipes/` when a stage starts. A recipe that a
running build is about to publish must not be edited until it finishes:
the build publishes the old text under the current version, and your edit
then needs another bump.

## Pins and sources

- Never edit digests by hand. After changing a manifest, a patch or a
  source URL, run `tools/canopa-tools.sh update-pins recipes/CATEGORY/NAME`.
- Download from upstream's own release location or a mirror upstream
  endorses; a trusted third party only when upstream has no HTTPS tarball,
  with the reason in `NOTES.md` (CONTRIBUTING.md, "Pins"). When moving a
  source, compare sha256 first: a byte-identical file needs no repin.
- Downloads are cached by file name in `.cache/distfiles`. A stale file
  with the same name fails the fetch with "source length mismatch";
  replace it.

## Commands

| Command | What it does |
| --- | --- |
| `tools/canopa-tools.sh check [--distfiles]` | Pins, build order, and manifest rules (`tools/check.sh` also runs `tools/lint.sh` for `docs/accounts.md`). Run before handing work back. |
| `tools/canopa-tools.sh lint` | Manifest publisher, forbidden prefixes, placeholders, and track suffixes. |
| `tools/canopa-tools.sh bump RECIPE...` | Bumps recipe revision for `main` or active `TRACK`. |
| `tools/canopa-tools.sh update-pins [PATH...]` | Downloads missing sources and repins manifests and sources. |
| `tools/canopa-tools.sh try CATEGORY/NAME` | Builds and signs one recipe against the published catalog without publishing. The log is `.cache/try/CATEGORY-NAME/build.log`. Safe beside a running build. `canopa-tools build` / `tools/build.sh --stage self` adopts the bundle while the recipe, catalog, cps, and worker configuration are unchanged. |
| `tools/canopa-tools.sh build [--keep-going] [CATEGORY/NAME...]` | Builds and publishes new or changed recipes into `canopa` after bootstrap. |
| `tools/build.sh [--stage self] --keep-going` | Runs the `stage0` → `stage1` → `stage2` → check bootstrap (or `--stage self` after bootstrap). Takes hours. |
| `tools/canopa-tools.sh image [--root DIR] [PACKAGE...]` | Smoke-tests published packages in a scratch image. |
| `tools/canopa-tools.sh iso --output FILE [--live PACKAGE]... PACKAGE...` | Writes a live image of published packages that boots from a USB stick or CD. `--live` packages, such as `system/canopa-live` (the installer, rescue tools and Wi-Fi), stay off the systems it installs. Needs `erofs-utils`. Takes about 15 minutes. |
| `tools/canopa-tools.sh disk --output FILE [--size SIZE] PACKAGE...` | Writes a bootable disk of published packages for cloud servers and virtual machines. Needs `systemd-repart`, `btrfs-progs`, `dosfstools` and `mtools`. Takes about 10 minutes. |
| `tools/canopa-tools.sh mint-track NAME` | Starts release track NAME from rolling canopa: its repository, the `track/NAME` tag and the `release/NAME` branch. Only when asked. |
| `tools/bump-cps.sh COMMIT` | Moves the tree to another CPS commit (CONTRIBUTING.md, "The CPS pin"). |

Test a recipe change with `canopa-tools try` and `canopa-tools check` before handing
work back. Run the full build only when asked. Start it detached, with its
output in a numbered log, and never under `nohup` (the ignored SIGHUP reaches
the sandbox and breaks Bash's trap tests):

```sh
setsid -f tools/canopa-tools.sh build --keep-going > .cache/run-N.log 2>&1 < /dev/null
```

Hosts missing seed tools pass `STAGE0_EXTRA_ROOTS` to `tools/build.sh`, and
pre-downloaded sources go in `CPS_DISTFILES` (or `CANOPA_DISTFILES` for
`tools/build.sh`). Per-recipe logs are in `.cache/rolling/logs/CATEGORY-NAME.log`;
failures are the `==> ... failed` lines of the run log.

## The build sandbox

Most build failures come from one of these:

- No network. Sockets are UNIX-only unless the recipe lifts the
  restriction: `sandbox { allow "socket:inet" "socket:inet6" }` for
  loopback servers in tests, `"socket:netlink-route"` for interface
  queries; CPS's build manual lists the others, such as
  `"syscall:ptrace"` and `"user-namespaces"`. There is no uevent netlink
  socket.
- The root is read-only, and the build runs unprivileged as `builder`. No
  `chown`, no `ldconfig` cache, no writes under `/usr` or `/etc`.
- CPS exports `DESTDIR` to the whole script. Test suites that install
  somewhere themselves need `env -u DESTDIR`.
- `/sys` is an empty directory, not sysfs. There is no usbfs and no
  `/etc/localtime`.
- Build toolchains do not run package triggers, so the caches they build
  on a real system are missing. Recipes that need one build a private
  copy: `glib-compile-schemas --targetdir`, `GVBINDIR` plus `dot -c` for
  Graphviz, `XML_CATALOG_FILES` for DocBook. This is deliberate; don't
  change CPS for it.
- Only what the toolchain requests is installed. A tool `configure` only
  probes for is easy to miss, and a test runner such as
  `dbus-run-session` needs its package (`system/dbus`) in the toolchain.
- The toolchain can already hold an older build of the package itself,
  for example through pytest. `pip3 install --root` then reports it as
  satisfied and installs nothing, so Python recipes pass
  `--ignore-installed`. Check that a bundle has more than its licenses;
  an import check passes on the toolchain's copy unless it asserts that
  the module's `__file__` is under `$DESTDIR`.
- MakeMaker installs XS modules read-only, and CPS strips them in place:
  Perl recipes with C code run `chmod u+w` on their `.so` files.

## Tests

Tests run in every recipe that has them, and a failure fails the build.
Never ignore a suite's exit status. When a test cannot pass in the
sandbox, skip that test alone, with a comment saying why, and list it
under `Tests` in `NOTES.md`.

Some recipes still carry leftovers of canopa-linux, the VM-based build
these recipes were imported from: `/build/evidence` copies, `run_test`
and `as_builder` wrappers, review scripts. The wrappers just run the
command; remove the evidence steps when you touch a recipe.

The header comment "Not built in this tree yet" dates from the BLFS
import and is only a comment; `staged-recipes.txt` chooses what the
bootstrap stages build. Remove it when you are changing a recipe anyway,
never on its own: any recipe change needs a bump and a rebuild of a
published version.

## Git

Commit and push only when the maintainer asks. Commit messages describe
the problem and the fix; see `git log` for the style.
