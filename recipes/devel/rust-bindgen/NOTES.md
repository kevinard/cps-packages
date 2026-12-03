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

BSD-3-Clause, from `bindgen-cli/Cargo.toml`. The binary links the
vendored crates statically; their licenses are neither in the
expression nor installed.
