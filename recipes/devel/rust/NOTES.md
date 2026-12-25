# devel/rust

- Upstream: https://www.rust-lang.org/ (repository: https://github.com/rust-lang/rust)
- Releases: https://github.com/rust-lang/rust/releases
- Sources:
  - `rustc-1.99.1-src.tar.xz` from static.rust-lang.org.
  - The 1.98.0 `rustc`, `rust-std` and `cargo` binary tarballs from
    static.rust-lang.org's `2026-08-20` directory, the stage0 compiler
    that `src/stage0` names.
  - `bootstrap.toml`, checked in.
- Book: https://www.linuxfromscratch.org/blfs/view/svn/general/rust.html

Rust stays at 1.99.1, the version CPS needs, while the development book
has 1.100.0 (`docs/blfs-migration.md`).

## Build

The seed has no Rust, so the recipe bootstraps from upstream's pinned
binary release, as BLFS does (`docs/bootstrap.md`). The script copies the
1.98.0 tarballs into `build/cache/2026-08-20`, where `x.py` finds them and
checks them against `src/stage0` instead of downloading. Bootstrapping
from an earlier `devel/rust` with a bootstrap request is an open question
in `docs/bootstrap.md`.

`bootstrap.toml` follows the book's `config.toml`, with these choices:

- The prefix is `/usr`, not BLFS's `/opt/rustc`, so `cargo` and `rustc`
  are on the build sandbox's `PATH`, which `system/cps` needs.
- LLVM is the shared system LLVM (`library/llvm`, `devel/llvm`), with
  `download-ci-llvm = false`.
- `lld = false`: no `rust-lld`, so `rustc` links through `cc` and GNU ld,
  as on Arch. `rust-lld` would be built from Rust's own copy of the LLVM
  sources, a second LLVM build. The system's lld (`devel/lld`, #44) does
  the same job for a crate that wants it: request `devel/lld` and pass
  `-C link-arg=-fuse-ld=lld`.
- `rustc` is built with ThinLTO (`lto = "thin"`) and one codegen unit per
  crate, as upstream's releases are. The tree's `-flto=auto` is turned off
  for the C and C++ objects in it: `rustc` links them without GCC's LTO
  plugin.
- No docs; the extended tools are `cargo`, `clippy`, `rustdoc` and
  `rustfmt`. Dependencies are locked and vendored, so the build is
  offline.

`LIBSSH2_SYS_USE_PKG_CONFIG` and `LIBSQLITE3_SYS_USE_PKG_CONFIG` make
Cargo link the system libssh2 and SQLite instead of bundled copies.

After the install, the script removes the installer's records under
`/usr/lib/rustlib` (they name the staging root), moves Cargo's bash
completion from `/etc/bash_completion.d` to `/usr/share`, and drops
`/etc`. The package requires `devel/gcc` because `rustc` links through
`cc`.

## Tests

By default the installed `rustc` compiles and runs one program, and
`cargo --version` runs. Upstream's whole suite runs only with the
`FULL_TESTS=1` option; it takes hours.

## Workarounds

The build needs more scratch space than most recipes, which the cache's
disk provides. With its full tests it may need more than the 12 hours each
build gets; set `CANOPA_BUILD_TIMEOUT` (`docs/blfs-migration.md`).
