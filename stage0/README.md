# Stage 0: the untrusted host seed

`seed.sh` copies the toolchain of the machine it runs on into a local CPS
repository, `.cache/stage0/repo`, under the publisher `seed`, signed with a
key it generates in `.cache/keys/seed.der`. It is the only step of the
Canopa build that takes binaries instead of sources.

**Do not trust anything built from it more than you trust the host.** The
seed exists only for stage 1, which builds every recipe from pinned sources
and takes from the seed what it has not built yet. Stage 2 rebuilds the
tree from stage 1 alone, a check confirms that the result builds itself,
and the seed is then discarded. See
[../docs/bootstrap.md](../docs/bootstrap.md).

## Requirements

- An x86_64 Arch Linux host (the script reads `pacman -Ql` for glibc,
  kernel headers, and Python, and assumes Arch's paths).
- gcc, binutils, make, bash, coreutils, the usual text and archive tools,
  patch, pkg-config, xz, Python with Meson and Ninja, gperf, Jinja2, pyelftools, bison, flex, m4, bc, perl,
  cpio, kmod, and libelf.
- Tools the host lacks can come from unpacked packages: set
  `STAGE0_EXTRA_ROOTS=/path/to/root1:/path/to/root2`, each a directory
  with `usr/bin/...` and Python's `site-packages` at the host's path.

## What it publishes

Component packages and one bundle, version `1.0.0-0`, carry the summary
"Stage 0 seed: untrusted host toolchain". `split.py` gives components the
identities used by source recipes: `system/glibc`, `system/gcc-libs`,
`devel/gcc`, `devel/binutils`, library packages, and build utilities.
`build/base` requires every component and stands in for the source-built
`build/base` until stage 1 has built it: recipes request it with
`bootstrap=#true`. Source-built components replace seed components in a
mixed toolchain, because the stage's own publisher comes first.
`build/sandbox` is the build environment that `tools/bootstrap-worker.kdl`
adds to every recipe, published from the same files as its recipe in
`recipes/build/sandbox`.

The seed has no Rust: the Rust recipe bootstraps from upstream's pinned
binary release, and CPS builds with that recipe's `devel/rust`.

Each layer copies every shared library its programs and extension modules
load. An extension module whose library the host does not have (Python's
`_tkinter` without Tk, for example) cannot load and is left out, with a
note. `host.txt` records the host's package versions.

## Running it

`tools/build.sh` runs it when `.cache/stage0/repo` does not exist yet.
`tools/build.sh --reseed` rebuilds it, which gives the seed a new catalog
digest and therefore discards the local canopa repository too: every
package was built from the old seed.

The seed records a combined digest of `seed.sh`, `split.py`, and the
`build/sandbox` files. After any of them changes, a
normal build refuses to reuse the old seed and requests `--reseed`; this
keeps new toolchain inputs from being silently absent in a cached seed.
The C layer includes the identity, locale, and process utilities used
by upstream test suites. The kernel layer copies the host's actual
libcrypto SONAME together with its matching OpenSSL headers.
