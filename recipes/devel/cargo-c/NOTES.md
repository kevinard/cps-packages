# devel/cargo-c

- Upstream: https://github.com/lu-zero/cargo-c
- Releases: https://github.com/lu-zero/cargo-c/releases
- Source: GitHub's archive of the `v0.10.28` tag, through the direct
  codeload endpoint, and the `Cargo.lock` that the release publishes as
  an asset, which the build uses in place of the tarball's.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/cargo-c.html

## Build

The crates come from `cargo-c-0.10.28-vendor.tar.gz`, which the recipe's
`sources.sh` writes with `tools/cargo-vendor.sh` from the release's
`Cargo.lock` (`docs/blfs-migration.md`). Cargo runs offline and
`--locked`, with two build jobs and two test threads; the script's
comment says these limit resources and provenance, not which tests run.

canopa-linux installed the licenses with a helper that existed only in
its VM and ran `chown -hR 0:0` on the staging root. The recipe installs
the license files with a plain loop, and the manifest names owners.

`libssh2-sys` and `libsqlite3-sys` link the system libraries through
pkg-config (`LIBSSH2_SYS_USE_PKG_CONFIG`,
`LIBSQLITE3_SYS_USE_PKG_CONFIG`).

## Tests

`cargo test --release` runs the upstream suite.

## License

cargo-c is MIT (`Cargo.toml`). The binaries link the vendored crates
statically, so the script installs the license files (`LICENSE*`,
`LICENCE*`, `COPYING*`, `COPYRIGHT*`, `NOTICE*`, `UNLICENSE*`) of the
crates built for them under `usr/share/licenses/cargo-c/vendor/CRATE/`.
It selects them with `cargo tree -e normal` for the build target, which
leaves out dev- and build-dependencies and other platforms' crates
(the vendor archive holds every platform's): 316 of the archive's 383.
Proc-macros stay in, since they emit code into the binaries.

`libgit2-sys` compiles its bundled libgit2 (there is no system
libgit2 in the toolchain), so its `libgit2/COPYING` is installed too,
as `vendor/libgit2-sys-*/libgit2-COPYING`; the version is spelled out
so an update fails until this is checked again. The other `-sys` crates
link the system libraries (`curl`, `openssl`, `libssh2`, `sqlite`,
`zlib`); `libnghttp2-sys` is built but unused, because the system curl
brings its own HTTP/2.

The expression is the AND of every crate's license, reduced where a
crate's choice already contains a license another crate requires
(`MIT AND (MIT OR Apache-2.0)` is `MIT AND Apache-2.0` here, since
Apache-2.0 alone is also required). `MPL-2.0+` (`bitmaps`, `im-rc`,
`sized-chunks`) is written `MPL-2.0`. The libgit2 C code adds
GPL-2.0-only WITH GCC-exception-2.0 (its linking exception), xdiff's
LGPL-2.1-or-later, PCRE2's BSD-3-Clause WITH PCRE2-exception, the
Android BSD-2-Clause `basename`, and CC0-1.0 xoroshiro. Rich Salz's
wildmatch notice has no SPDX identifier and is
`LicenseRef-wildmatch`; its text is in libgit2's `COPYING`.
