# Bootstrap

Canopa is bootstrapped from a host toolchain in stages. Every stage builds
the same recipes with CPS. What changes between stages is the publisher a
stage publishes as and the catalogs its toolchains resolve from. Only stage 0
copies binaries from a host. The goal is a `canopa` repository whose
packages were all built from these recipes, by packages of the same
repository, so that it rebuilds itself without any earlier stage.

```
stage 0  host toolchain ──copy──▶ seed               (publisher "seed", untrusted)
stage 1  recipes, toolchains from bootstrap + seed ──cps build──▶ bootstrap   (publisher "bootstrap")
stage 2  recipes, toolchains from canopa + bootstrap ──cps build──▶ canopa    (publisher "canopa")
check    recipes, toolchains from canopa only ──cps build──▶ identical to stage 2?
self     changed recipes, toolchains from canopa only ──cps build──▶ canopa
```

A stage's packages have the same names as the final ones.
`cps://seed/system/glibc`, `cps://bootstrap/system/glibc`, and
`cps://canopa/system/glibc` are three builds of one package from three
publishers. The stage is the publisher, not part of the name, for three
reasons. One recipe serves every stage. A seed component can stand in for
the source package it will be replaced by. And images, which configure only
`canopa`, can never install a stage package.

The recipes, the seed, and `tools/build.sh` implement these stages. They
first ran end to end on 2026-11-30: every staged recipe reproduced its
stage-2 packages in the check. The staged recipes' tests need accounts and
`/etc/hosts` for the `builder` user, which `build/sandbox` provides as every
build's environment, and some lift the sandbox's socket restrictions for
loopback IP and route netlink.

## Running the stages

```sh
tools/build.sh --keep-going          # stage 0, stage 1, stage 2, and the check
tools/build.sh --stage 1 --keep-going
tools/build.sh --stage 2 system/shadow
tools/build.sh --stage check
tools/build.sh --stage self          # after the check, from canopa alone
```

Without `--stage`, the driver runs stage 1, stage 2, and the check in
turn, and stops after a stage with failures.

The earlier stages exist only to reach a `canopa` that builds itself, so
they build only the *staged recipes*: those listed in
[`staged-recipes.txt`](../staged-recipes.txt), and everything they need.
A recipe needs the recipes it follows in `cps recipe order` and the
producers of its bootstrap requests, which must be in `canopa` before
`self` can satisfy those requests. Today that is 139 of the 685 recipes:
the LFS tree with CPS, and the 46 drafts it needs, such as Linux-PAM, its
policy packages, and LLVM and Rust for CPS. Named recipes, with everything
they need, replace that set, and `--all` stages every recipe. To add a
recipe to the staged set, list it there.

Everything goes to the git-ignored `.cache/`:

| Path | Contents |
| --- | --- |
| `stage0/repo` | The seed, publisher `seed` |
| `stage1/` | Stage 1: `repo/` (publisher `bootstrap`), `bundles/`, `logs/`, and the staged tree in `work/` |
| `stage2/` | Stage 2, the same for publisher `canopa`. `tools/image.sh` installs from here. |
| `check/` | The check's bundles and logs. It publishes nothing. |
| `sources/` | The source cache that every stage shares |
| `keys/` | Throwaway seed, bootstrap, canopa, and builder keys |

The staged tree is `recipes/` with only its publishers changed. The package
templates name the stage's publisher, and each toolchain pins this
machine's catalogs for the stage. Committed recipes pin `canopa` alone with
an all-zero placeholder and name no publisher in a request; `tools/lint.sh`
enforces both. Each stage is derived from the previous stage's final
catalog. When that catalog changes, for example after `--reseed` or after
stage 1 publishes again, the next stage is discarded and starts over.

A published version is immutable, so a recipe is rebuilt only when it
changes or, in `self`, is *stale*: one of its bootstrap requests was absent
when it was built, and `canopa` now publishes the package. The driver
reports a stale recipe and fails it; with `--bump-stale` it increases the
recipe's revision in `recipes/` and rebuilds it, and the bumps are then
committed like any other rebuild.

A new version of a package in a recipe's toolchain does not make the recipe
stale. A package built correctly from what it had stays valid, and
rebuilding every package whose toolchain changed would rebuild most of the
tree for changes that rarely reach their content: nearly every toolchain
holds `build/base`'s closure. The check finds the packages whose content
does depend on a toolchain package, such as a static binary that links an
older C library; bump the revision of those.

## Stage 0: the host seed

`stage0/seed.sh` copies the C/C++ compiler, binutils, glibc, Python with
Meson, Ninja, Jinja2, and pyelftools, the kernel build tools, and the
utilities recipes run from an Arch Linux host. `stage0/split.py` assigns
these files to component packages with the identities of their eventual
source replacements, such as `system/glibc`, `devel/gcc`,
`system/gcc-libs`, and `library/gmp`, and publishes one bundle,
`build/base`, that requires every component. It stands in for the
source-built `build/base` until stage 1 has built that. Paths use the same
merged `/usr` layout as the Canopa filesystem, and Bash's `sh` link is
mediated.

The seed has no Rust. The Rust recipe bootstraps from upstream's pinned
binary release, as BLFS does, and CPS builds with that recipe's
`devel/rust`.

The seed remains **untrusted**: it is only as good as the host. Each
machine signs its seed catalog with a local key, which is why committed
toolchain pins are all-zero placeholders. The seed records a freshness
digest of both `seed.sh` and `split.py`; changing either requires
`--reseed`. See [stage0/README.md](../stage0/README.md).

## Build cycles

A recipe is built once per stage, and a toolchain request is normally
*ordered*: `cps recipe order` puts the recipe that produces the requested
package earlier in the same stage. Some packages need each other, though.
Linux-PAM links `libsystemd` for its logind support, and systemd's PAM
support needs Linux-PAM. GCC needs a C library and Glibc needs a compiler.
BLFS solves this by building systemd twice: without PAM in LFS, and again
after Linux-PAM. Arch Linux builds `pam` against the `systemd-libs` already
in its repository, then `systemd` against that `pam`. Both take one side of
the cycle from an earlier build. Here, the recipe says so with a CPS
[bootstrap request](https://github.com/kevinard/cps/blob/main/docs/maintainer/builds.md#bootstrap-requests):

```kdl
toolchain solver="sat-v2" {
    publisher "canopa" catalog-sha256="..." key-sha256="..."
    package "build/meson"
    package "library/systemd" bootstrap=#true
}
```

A bootstrap request:

- adds no build-order edge, so `cps recipe order` sees no cycle;
- resolves like any request, by publisher order. It gets this stage's
  build when that one is already published, and otherwise the previous
  stage's;
- is left out when no pinned catalog offers the package. Only stage 1 can
  hit this case, when the seed lacks the package. The build attestation records
  the absent request. The recipe must build either way, for example through
  a Meson `auto` feature or configure-time detection. Stage 2 always has
  the package, because stage 1 built every recipe, and the driver rejects
  an absent bootstrap request from stage 2 on.

Ordinary requests must resolve from the stage's own publisher.
`tools/stage.py` checks each attestation for this before the driver
publishes, so a producer that failed under `--keep-going` cannot silently
hand its dependents a previous stage's package.

Each cycle in the tree is one kind of bootstrap request:

| Recipes | Bootstrap request | What stage 1 gets |
| --- | --- | --- |
| The compiler loop: the 36 recipes of `build/base`'s runtime closure, such as GCC, Binutils, Glibc, Make, Bash, Coreutils, Perl, and the libraries they link | `build/base`, and each tool they use outside the loop, such as `devel/python`, `devel/meson`, or `devel/bison` | the seed's `build/base` and tools, with whatever stage 1 has already built in their place |
| `system/coreutils` | `library/libcap`, `library/openssl`, `library/libselinux` and `library/systemd`, libraries built after `build/base` whose runtime closure they join through Coreutils | the seed's libcap and OpenSSL; no libselinux, so no SELinux support (`chcon`, `runcon`, `-Z`); no libsystemd, so `who` and `users` read utmp |
| `system/util-linux` | `library/systemd`, which links it | nothing: `wall` and `write` read utmp |
| `build/sandbox`, the build environment of every recipe | `build/base` | the seed's `build/base` |
| `library/linux-pam` | `library/systemd` | nothing: logind support is off |
| `library/libva` | `library/mesa`, `apps/mesa` | nothing: no GLX support |
| `system/blfs-shell-config` | `devel/xorg-build-config` | nothing |
| `library/libgudev` | `library/umockdev`, which links it | nothing: the tests are not built |
| `library/freetype` | `library/harfbuzz`, which links it | nothing: one test skips itself |
| Python recipes that build their own test tools, such as pytest's build closure, setuptools, packaging, Jinja2, attrs, and filelock | the test tools: pytest, hypothesis, virtualenv, trio, pytest-xdist, and others | nothing: the tests that need them do not run |
| `library/ruby-diff-lcs` | `library/ruby-rspec`, which needs it at run time | not staged; a build without it runs no specs |
| `library/ruby-coderay` | `library/ruby-rspec`, whose specs check its highlighting | not staged; a build without it skips the specs |
| `library/ruby-rspec` | `library/ruby-thread-order`, whose specs run with RSpec | not staged; a build without it skips the two specs that use it |
| `devel/ruby` | `library/ruby-rspec`, which needs Ruby | not staged; a build without it skips `test-syntax-suggest` |
| `system/hwdata` | `system/pciutils`, whose `lspci` its tests run | not staged; `make check` needs `lspci` |

Every other toolchain request is ordered: every recipe outside the loop
requests `build/base`, or a [`build/` theme](../CONTRIBUTING.md#toolchains)
that requires it, after the loop. The loop requests tools by name, not
through a theme, because the seed publishes only `build/base` and the
tools. The BLFS importer writes the bootstrap requests of the drafts: one for each build requirement that closes a cycle against
canopa-linux's build order, and Linux-PAM's, whose cycle runs through
systemd, an LFS recipe.

The run-time cycles that the BLFS import broke (p11-kit and make-ca, for
example) are not toolchain requests and stay broken as
[the BLFS import](blfs-migration.md) describes: images install the dropped
package explicitly.

`library/systemd` holds libsystemd, libudev, their headers, and the
`pkg-config` files, and comes from the systemd recipe. A package that links
these libraries requests only `library/systemd`, so its build does not
need systemd itself. systemd is built with `-Dpam=enabled` and an ordered
request for `library/linux-pam`, so Linux-PAM builds first, against an
earlier `library/systemd`. Shadow is built with Linux-PAM and the BLFS
service policies, as in canopa-linux's `pam-system-transition` batch.

## Stages 1 and 2, the check, and self

**Stage 1** publishes as `bootstrap`. Toolchains resolve from `bootstrap`,
then `seed`. The staged recipes build in `cps recipe order`. The first
recipes take their compiler and C library from the seed through bootstrap
requests for `build/base`. Everything after them uses what stage 1 has
built. Packages whose bootstrap request found nothing come out with fewer
features, such as Linux-PAM without logind.

**Stage 2** publishes as `canopa`. Toolchains resolve from `canopa`, then
`bootstrap`; the seed is not configured at all. The staged recipes build
again, in the same order. Each package is now built only from source-built packages,
and every bootstrap request is satisfied.

**The check** rebuilds the staged recipes with toolchains from `canopa`
alone, in the same order, and compares each output with its stage-2 build: the
digests of every expanded manifest and payload file must be identical. The
check builds each recipe once and signs nothing. If every output is identical, `canopa` is a fixed point: it
builds itself. A difference, listed in `.cache/check/logs/*.compare`, means
that a package's content depends on which stage built its inputs, usually
because a feature was detected differently, or because the package
embeds an input that changed, as a static binary embeds its C library.
Fix the recipe, for example with an explicit feature flag, bump its
revision, rebuild it, and run the check again.

A check of the whole staged set that passes writes
`.cache/stage2/independent`. From then on, stages 1 and 2 and `--reseed`
refuse to run, because rebuilding stage 1 would discard `canopa` and what
`self` published to it. `--rebootstrap` starts over on purpose: it discards
stage 1, stage 2 (`canopa` itself), and the check. `.cache/stage0` and
`.cache/stage1` can be deleted.

**`--stage self`** needs that mark. It builds new and changed recipes,
every recipe unless some are named, with toolchains from `canopa` alone and
publishes them to `canopa`, the way the distribution builds from then on.
Each build runs once and signs a provenance attestation by default (leaving
its catalog reproducibility status `unverified` until verified asynchronously
with `cps repo reproducibility verify`, or marked `non-reproducible`); pass
`--check-reproducible` to run a second sandbox build synchronously.
This is where the drafts outside the staged set are built for the first
time. Bootstrap requests resolve to the package's earlier
build in `canopa` itself, like Arch's `pam` and the `systemd-libs` already
in its repository. A draft whose bootstrap request `canopa` cannot fill yet
builds without it, as `library/libva` does before Mesa; once the package is
published, the draft is stale and `--bump-stale` rebuilds it. The recipes
do not change. Building from scratch again
means running stages 0 to 2 and the check on a new host.

## What is left

1. **Official keys and a published seed.** Today every builder seeds
   locally. Once a project-signed `canopa` catalog exists, commit its digest
   and trust root pins and drop the all-zero convention.

Not decided yet:

- Rust could bootstrap from an earlier `devel/rust` with a bootstrap
  request, as Arch does, instead of upstream's binary release. Upstream
  supports building with the previous release, so this needs a recipe that
  can tell which compiler it got.
- Multiple architectures: recipes say `architecture="x86_64"`. An aarch64
  port needs either per-architecture recipes or a way to instantiate one
  recipe per architecture.
- `system/canopa-trust` waits for the mirror's TUF root ceremony.

## Where the tree came from

The [LFS recipe migration](lfs-migration.md) maps the complete
[final-system inventory](lfs-packages.tsv) to source recipes, including
the compiler and its math dependencies, and the [BLFS import](blfs-migration.md)
adds 592 drafts. Before the stages, the tree was a two-tier mix: the LFS
recipes pinned `seed` next to `canopa`, requested seed bundles, selected
Canopa packages with publisher-qualified requests, and broke five cycles
with `cps://seed/` requests, which tied them to the seed forever. In that
setup the source compiler, Binutils, Glibc, and math libraries had
reproducible builds, and a Canopa-only installed image passed file,
ELF-runtime, compiler, Python, cryptographic, D-Bus, and system-tool
checks, and built a reproducible native C package with `build/base`
without a seed publisher.
