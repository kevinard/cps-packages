# devel/cbindgen

- Upstream: https://github.com/mozilla/cbindgen
- Releases: https://github.com/mozilla/cbindgen/tags
- Source: GitHub's archive of the `v0.29.4` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/cbindgen.html

## Build

The crates come from `cbindgen-0.29.4-vendor.tar.gz`, which the recipe's
`sources.sh` writes with `tools/cargo-vendor.sh` from the tarball's
`Cargo.lock` (`docs/blfs-migration.md`). Cargo runs offline and
`--locked`, with two build jobs and two test threads; the script's
comment says these limit resources and provenance, not which tests run.

canopa-linux installed the licenses with a helper that existed only in
its VM and ran `chown -hR 0:0` on the staging root. The recipe installs
the license files with a plain loop, and the manifest names owners.

## Tests

`cargo test --release` runs the upstream suite with
`CBINDGEN_TEST_VERIFY=1`:

- The integration tests compile every generated header with `gcc`, `g++`
  and `cython`, so the toolchain requests `library/python-cython`.
- The expansion fixtures call `rustc -Zunpretty=expanded`, an unstable
  option. `RUSTC_BOOTSTRAP` enables it only for their crates
  (`bitfield`, `expand`, `expand_dep`), and the output is compared with
  upstream's expectations.

## License

MPL-2.0, from `Cargo.toml`. The binary links the vendored crates
statically; their licenses are neither in the expression nor
installed.
