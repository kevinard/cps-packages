# devel/rust-bindgen

- Upstream: https://github.com/rust-lang/rust-bindgen
- Releases: https://github.com/rust-lang/rust-bindgen/tags
- Sources:
  - GitHub's archive of the `v0.73.2` tag.
  - `rust-bindgen-0.73.2-vendor.tar.gz`, the crates `Cargo.lock` names.
    `sources.sh` generates it with `tools/cargo-vendor.sh`, which writes a
    reproducible archive (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/rust-bindgen.html#rust-bindgen

## Build

Cargo builds offline and locked from the vendored crates, with a private
`CARGO_HOME` whose `config.toml` comes from the vendor archive. The
script installs only `bindgen` and generates its bash and zsh
completions.

The license files are installed directly; canopa-linux used a helper
script that existed only in its VM.

## Tests

`cargo test --release` runs the upstream suite with two threads, and a
failing test fails the build.

## License

bindgen is BSD-3-Clause (`bindgen-cli/Cargo.toml`). The binary links
the vendored crates statically, so the script installs the license
files (`LICENSE*`, `LICENCE*`, `COPYING*`, `COPYRIGHT*`, `NOTICE*`,
`UNLICENSE*`) of the crates built for it under
`usr/share/licenses/rust-bindgen/vendor/CRATE/`. It selects them with
`cargo tree -e normal -p bindgen-cli` for the build target, which
leaves out the test crates, dev- and build-dependencies and other
platforms' crates: 42 of the archive's 71. Proc-macros stay in, since
they emit code into the binary.

The expression is the AND of every crate's license, reduced where a
crate's choice already contains a license another crate requires:
`MIT` absorbs the `MIT OR ...` crates; `clang-sys` adds Apache-2.0,
`libloading` ISC, and `unicode-ident` Unicode-3.0.
