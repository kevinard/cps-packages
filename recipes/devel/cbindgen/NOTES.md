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

cbindgen is MPL-2.0 (`Cargo.toml`). The binary links the vendored
crates statically, so the script installs the license files
(`LICENSE*`, `LICENCE*`, `COPYING*`, `COPYRIGHT*`, `NOTICE*`,
`UNLICENSE*`) of the crates built for it under
`usr/share/licenses/cbindgen/vendor/CRATE/`. It selects them with
`cargo tree -e normal` for the build target, which leaves out dev- and
build-dependencies and other platforms' crates: 41 of the archive's
72. Proc-macros stay in, since they emit code into the binary.

The expression is the AND of every crate's license, reduced where a
crate's choice already contains a license another crate requires:
`MIT` absorbs the `MIT OR ...` crates, `unicode-ident` adds
Unicode-3.0, and `ryu` keeps its `Apache-2.0 OR BSL-1.0` choice.
