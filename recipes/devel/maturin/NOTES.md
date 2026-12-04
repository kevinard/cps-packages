# devel/maturin

- Upstream: https://github.com/PyO3/maturin
- Releases: https://github.com/PyO3/maturin/releases
- Source: GitHub's archive of the `v1.16.0` tag. The PyPI sdist leaves
  out `tests/`.

Written for this tree as the PEP 517 build backend of Rust-based Python
modules (`library/python-cryptography`); no book page.

## Build

The crates come from `maturin-1.16.0-vendor.tar.gz`, which `sources.sh`
writes with `tools/cargo-vendor.sh` from `Cargo.lock`. Cargo runs offline
and `--locked` with upstream's default features (`full` and `rustls`).

The PyPI sdist bootstraps through setuptools-rust, which the tree does
not package. Instead, Cargo builds maturin, and the new binary packs
itself as a bin-bindings wheel (`[tool.maturin] bindings = "bin"`), the
way upstream builds its release wheels. pip installs that wheel: the
`maturin` binary and the `maturin` Python module, which frontends import
as the build backend. `--compatibility linux` skips the manylinux audit.

## Tests

`cargo test` runs the unit tests (`--lib --bins`) and the CLI snapshot
tests (`tests/cli.rs`, trycmd). Fifteen unit tests in `build_options` and
`metadata` are skipped by name: they run `cargo metadata` on test crates
that depend on PyO3 (`test-crates/pyo3-*`), and PyO3 is not among the
vendored crates, so Cargo cannot resolve them offline. The integration suite, `tests/run.rs`, is
not run: it builds the crates in `test-crates/`, each with its own
`Cargo.lock` of crates.io dependencies (PyO3, uniffi, cffi) that the
vendored archive does not hold, and installs the built wheels and test
requirements (cffi, uniffi-bindgen, pip upgrades) into fresh virtualenvs
from PyPI.

## License

maturin is `MIT OR Apache-2.0`. The binary links the vendored crates
statically, so the script installs the license files of the crates built
for it (`cargo tree -e normal`) under
`usr/share/licenses/maturin/vendor/CRATE/`.

The expression is the AND of every built crate's license, reduced where
a crate's choice already contains a license another crate requires:
`MIT` and `Apache-2.0` absorb the `MIT OR Apache-2.0` crates, ring adds
ISC, target-lexicon Apache-2.0 WITH LLVM-exception, cbindgen and
version-ranges MPL-2.0, webpki-roots CDLA-Permissive-2.0, and
libbz2-rs-sys bzip2-1.0.6.
