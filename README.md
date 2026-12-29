# Canopa OS packages

The build recipes of Canopa OS, in one repository, the way Alpine keeps
`aports` and OpenIndiana keeps `oi-userland`. Every package in the Canopa
repositories is built from a recipe here with
[CPS](https://github.com/kevinard/cps), the Canopa Package System. CPS
builds each recipe offline in a sandbox from pinned inputs, signs build
evidence, and publishes signed packages.

Canopa OS is a Btrfs-root, UEFI, systemd-boot system with a merged `/usr`.
Packages never ship files under `/var`.

Source recipes cover all 82 final-system entries from the Canopa LFS build.
The [migration guide](docs/lfs-migration.md) records the package splits,
source updates, and test scope. The `build/` metapackages provide build
environments: `build/base` for C and C++, and themes on top of it for
Meson, CMake, Autotools, Python, Perl, and Rust. The tree builds in [stages](docs/bootstrap.md), from a host seed
to a `canopa` repository that rebuilds itself.

The 593 packages of the Canopa BLFS build were imported as 592 recipe
drafts, and `tools/build.sh --stage self` now builds most of them. The
[BLFS import guide](docs/blfs-migration.md) says how they were made, how to
build them, and what each needs first.

Further recipes, drawn from BLFS and Arch Linux, cover a Dell XPS 13 9315
running the Canopa desktop: LUKS2 and Btrfs root, a measured UKI, greetd,
PipeWire, NetworkManager, CUPS, Docker and the desktop applications.
`system/canopa-laptop` and `apps/canopa-laptop-desktop` pull in the base
system and the session. [docs/laptop-packages.tsv](docs/laptop-packages.tsv)
maps each package installed on that laptop under Arch to its Canopa
packages.

Other x86_64 machines install metapackages in three layers:
`system/canopa-base` (boot and base system), a role
(`system/canopa-desktop` or `system/canopa-server`), and hardware
(`system/canopa-cpu-{intel,amd}`, `system/canopa-gpu-{intel,amd,nvidia}`,
`system/canopa-vm-guest`, or `system/canopa-hw-generic` for all of them).
Firmware is split by vendor as Arch splits it. Services follow Arch's
default-off policy: `system/systemd` ships `disable *` as its last preset,
and the role and hardware packages ship the presets that enable their
units ([system/canopa-base/NOTES.md](recipes/system/canopa-base/NOTES.md)).

## Layout

| Path | What it holds |
| --- | --- |
| `recipes/CATEGORY/NAME/` | One recipe: `build.kdl`, its manifest templates, and checked-in sources such as patches and config fragments. The directory is the name of the package it produces. |
| `stage0/` | The bootstrap seed: a script that copies this host's toolchain into a local repository. **Untrusted**; see [stage0/README.md](stage0/README.md). |
| `tools/` | The build, pin, and check scripts. |
| `docs/` | [Bootstrap stages](docs/bootstrap.md), [release tracks](docs/tracks.md), [LFS recipe migration](docs/lfs-migration.md), [BLFS import](docs/blfs-migration.md), [accounts that own packaged files](docs/accounts.md), [laptop package map](docs/laptop-packages.tsv), and [CPS on other distributions](docs/foreign-distros.md). |
| `cps.pin` | The exact CPS commit this tree is written for. |
| `canopa-tools.pin` | The commit of canopa-tools that runs this tree. |
| `staged-recipes.txt` | The recipes the [bootstrap stages](docs/bootstrap.md) build. |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Recipe conventions and policy. |
| `.cache/` | Everything a build produces. Git-ignored. |

Categories: `system/` (the base OS), `library/` (shared libraries),
`devel/` (compilers and build tools), `build/` (build metapackages that only
recipes request), and `apps/` (everything else). Recipes are found by
`cps recipe order`, so the layout needs no index file.

Why one directory per recipe: a recipe and the files it pins by digest
(templates, patches, config fragments) change together, and one directory
makes the review and the `git log` of a package one path. Why a separate
`stage0/`: the seed is not a recipe. It is the one input that is not built
from pinned sources, and keeping it out of `recipes/` makes it obvious that
nothing published may depend on it once the stages have run.

## Quickstart

On an x86_64 Arch Linux host, as an ordinary user, with Rust, `git`,
`openssl`, `curl`, and Bubblewrap with unprivileged user namespaces:

```sh
tools/build.sh --keep-going  # cps, seed, stage 1, stage 2, then the check
tools/canopa-tools.sh image  # install rolling into a scratch image and verify it
tools/canopa-tools.sh iso --output canopa.iso --live system/canopa-live PACKAGE...  # write a live image that boots from USB or CD
tools/canopa-tools.sh disk --output canopa.raw PACKAGE...  # write a disk for cloud servers and virtual machines
tools/canopa-tools.sh check  # pins, build order, and manifest rules (tools/check.sh also checks docs/accounts.md)
```

`tools/build.sh` does the whole flow:

1. `tools/cps.sh` builds the CPS commit from `cps.pin` into `.cache/cps/`
   (from `CPS_SOURCE`, a checkout or URL, or the URL in `cps.pin`).
2. `stage0/seed.sh` copies the host's gcc, binutils, glibc, and tools into
   seed packages and publishes them under publisher `seed`.
3. It creates throwaway keys in `.cache/keys/` on first run: one per
   publisher (`seed`, `bootstrap`, `canopa`) and a builder key.
4. For each stage, it stages `recipes/` with the stage's publishers, and
   for each recipe in `cps recipe order` order pins the toolchain to the
   stage's catalogs with `cps recipe repin`, fetches sources, runs
   `cps build --key` for a signed attestation (pass `--check-reproducible`
   to run a second build synchronously, or verify asynchronously via
   `cps repo reproducibility`), checks that
   the attestation used this stage's packages, approves the recipe digest
   in the stage's publish policy, and runs `cps publish bundle`. Stage 1
   publishes as `bootstrap` from the seed, stage 2 as `canopa` from stage 1,
   and the check rebuilds from `canopa` alone and compares the outputs. The
   stages build only what the tree needs to become independent; the BLFS
   drafts outside it wait for `tools/build.sh --stage self`.

See [docs/bootstrap.md](docs/bootstrap.md) for what each stage reads, how
recipes break build cycles with bootstrap requests, and `--stage self`, the
mode for after the check.

Rerunning it skips published recipes whose source pins, templates, recipe,
and previous-stage catalog are unchanged. Their exact toolchain catalog pins
stay frozen with that build, so adding an unrelated package does not change
an existing version's attestation, and a new version of a toolchain package
does not rebuild the recipes built with the old one; the check finds the
packages whose content depends on it. The bootstrap worker configuration
in `tools/bootstrap-worker.kdl` names `build/sandbox` as every recipe's
build environment; set `CPS_WORKER_CONFIG` to use a different configuration
that keeps that environment. CPS sets no build limits: each build's scratch
space is on the cache's disk under `.cache/scratch`, and
`CANOPA_BUILD_TIMEOUT` (default `12h`, a `timeout` duration) bounds it.
Name recipes to build only those, as
in `tools/build.sh --stage 2 library/sqlite`.

Committed recipes pin `canopa` by the all-zero digest: each stage's catalog
is built on each machine and signed with that machine's key, so its digest
is not knowable in advance. Everything else (manifests, sources) is pinned for
real, and `tools/check.sh` fails when a pin is stale.

## Day-to-day

```sh
tools/canopa-tools.sh bump recipes/library/sqlite  # bump revision before editing a published version
$EDITOR recipes/library/sqlite/build.kdl           # new version, URL, source name
tools/canopa-tools.sh update-pins recipes/library/sqlite  # download, then repin like updpkgsums
tools/canopa-tools.sh try library/sqlite           # build and sign without publishing
tools/canopa-tools.sh build library/sqlite         # build and publish into rolling canopa
tools/canopa-tools.sh check
```

For the initial host-seed bootstrap (`stage0` → `stage1` → `stage2` → check),
use `tools/build.sh`. Once independent, day-to-day builds and track management
use `canopa-tools` (configured by [repo.kdl](repo.kdl)). `main` is rolling;
supported releases are [release tracks](docs/tracks.md), each on its own branch.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the rules every recipe follows.
