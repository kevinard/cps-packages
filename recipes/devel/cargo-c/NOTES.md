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

MIT, from `Cargo.toml`. The binaries link the vendored crates
statically; their licenses are neither in the expression nor
installed.
