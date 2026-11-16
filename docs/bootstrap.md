# Bootstrap roadmap

Canopa is bootstrapped in three stages. Each stage builds with CPS, from
pinned recipes, and the output of each stage is the toolchain of the next.
Only stage 0 copies binaries from a host.

```
stage 0  host toolchain ──copy──▶ seed repository (publisher "seed", untrusted)
stage 1  seed ──cps build──▶ devel/gcc, devel/binutils, system/glibc, … (publisher "canopa")
stage 2  stage-1 toolchain ──cps build──▶ the whole tree, repeated until it reproduces itself
```

## Stage 0: the host seed (works today)

`stage0/seed.sh` copies the C/C++ compiler, binutils, glibc, and the
utilities recipes run from an Arch Linux host. `stage0/split.py` assigns
these files to component packages with the identities of their eventual
source replacements, such as `system/glibc`, `devel/gcc`, `system/gcc-libs`,
and `library/gmp`.

| Bundle | Required components |
| --- | --- |
| `build/seed-c` | C/C++ compiler, binutils, make, Bash, base utilities, headers, and the libraries they load |
| `build/seed-rust` | The C bundle plus rustc, cargo, and the host Rust standard library |
| `build/seed-meson` | The C bundle plus Python, Meson, Ninja, gperf, Jinja2, and pyelftools |
| `build/seed-kernel` | The C bundle plus bison, flex, M4, bc, Perl, cpio, kmod, and kernel build libraries |

The bundles carry dependencies rather than overlapping payloads. Paths use
the same merged `/usr` layout as the Canopa filesystem. Bash's `sh` link is
mediated. Source libraries can replace seed libraries in a mixed toolchain
because they have the same package identities and the `canopa` publisher
comes first. Explicit `cps://seed/...` selectors retain an older bootstrap
input where choosing the new source package would create a cycle.

The seed remains **untrusted**: it is only as good as the host. Each
machine signs its seed catalog with a local key. Committed toolchain pins
are therefore all-zero placeholders; `tools/build.sh` repins its staged
copy to the local seed and Canopa catalogs. Neither local catalog pins nor
throwaway private keys are committed. The seed records a freshness digest
of both `seed.sh` and `split.py`; changing either requires `--reseed`.

`system/elf-runtime` is now a compatibility metapackage requiring the
source-built `system/glibc` and `system/gcc-libs`. It no longer copies host
runtime files into the distribution.

## Stage 1: a CPS-built toolchain

Goal: no published package depends on `seed` at run time, and the
toolchain itself is built by CPS from pinned sources.

The [LFS recipe migration](lfs-migration.md) maps the complete
[final-system inventory](lfs-packages.tsv) to source recipes, including
the compiler and its math dependencies. A recipe is validated by its
successful reproducible build and image checks, not merely its presence
in that inventory.

The source compiler, Binutils, Glibc, and math libraries have reproducible
builds. `devel/linux-headers` exports UAPI independently of the kernel.
`system/bubblewrap` and `library/libcap` supply CPS's sandbox runtime.
`build/base` contains only Canopa C/C++ tools, libraries, and utilities;
both builds compile and run threaded C and C++17 programs with LTO.

A Canopa-only installed image passes file and ELF-runtime verification,
native compiler checks, and Python, cryptographic, D-Bus, and system-tool
checks. Its installed CPS and Bubblewrap also build a reproducible native
C package using `build/base`, with no seed publisher configured.

The remaining bootstrap milestones are:

1. Add a source-built Rust toolchain for `system/cps` before removing
   `build/seed-rust`.
2. Rebuild recipes against `build/base` with new package revisions, then
   compare subsequent bootstrap rounds. Packages may request additional
   source-built tools explicitly.

Cycles appear at this point (gcc needs glibc headers, glibc needs gcc;
util-linux can use libsystemd, systemd needs libmount). `cps recipe order`
reports them; break each by building the first side against the previous
stage's catalog, which is what the seed is for.

## Stage 2: the fixed point

Rebuild the whole tree, including the toolchain, with the stage-1
toolchain, then again with the result. When a round produces byte-identical
packages (`cps build --check-reproducible` within a round, `cps repo
verify-rebuild` across rounds), the tree is self-hosting and the seed can be
deleted. From then on, recipes pin the published `canopa` toolchain catalog
for real, and bumping it is an ordinary reviewed `cps recipe repin`
change.

## What is not decided yet

- Official keys and a published seed: today every builder seeds locally.
  Once a project-signed stage-1 catalog exists, commit its digest and trust
  root pins and drop the all-zero convention.
- Multiple architectures: recipes say `architecture="x86_64"`. An aarch64
  port needs either per-architecture recipes or a way to instantiate one
  recipe per architecture.
- `system/canopa-trust` waits for the mirror's TUF root ceremony.
