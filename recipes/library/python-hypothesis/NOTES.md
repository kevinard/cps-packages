# library/python-hypothesis

- Upstream: https://github.com/HypothesisWorks/hypothesis
- Releases: https://pypi.org/project/hypothesis/ (tags `vVERSION`)
- Source: GitHub's archive of the `v6.170.27` tag. The PyPI sdist leaves
  out the tests.

Written for this tree as a test dependency of `library/python-pytest` and
other Python recipes; no book page.

## Build

hypothesis builds with maturin (`devel/maturin`): its `hypothesis._native`
extension is a PyO3 crate in `hypothesis/rust/`. The crates come from
`hypothesis-6.170.27-vendor.tar.gz`, which the recipe's `sources.sh`
writes from that directory's `Cargo.lock`, packed like
`tools/cargo-vendor.sh` packs them; that tool only vendors a lockfile at
the top of the archive. Cargo runs offline and `--locked`, with two build
jobs.

## Tests

- `cargo test` in `hypothesis/rust/`, upstream's `check-rust-tests` task.
- pytest runs, against the built wheel in a venv and with upstream's
  `-X dev`, the directories of upstream's tox `cover` environment
  (`tests/cover`, `tests/pytest`, `tests/conjecture`) and the attrs tests
  of its `rest` environment (`tests/attrs`), with two pytest-xdist
  workers where upstream uses `-n auto`.
  `library/python-pexpect` runs the interactive-example and debugger
  tests, `devel/git` the storage directory's `.gitignore` tests, and
  `system/tzdata` provides the zones the zoneinfo tests load.

Upstream also passes `-bb`. It is left out: hypothesis's caches key
dicts by tuples that mix bytes and ints, so a hash collision makes Python
compare bytes with an int, which `-bb` turns into an error. With random
hash seeds, a different test fails on each run.

The six tests in `tests/cover/test_custom_reprs.py` that use syrupy's
`snapshot` fixture are deselected (`-k`): syrupy is not packaged.

The rest of upstream's `rest`, `nocover` and `niche` environments is not
run: those tests need packages the tree lacks (numpy, pandas, Django,
redis, lark, libcst, black, crosshair, watchdog, typing-extensions,
syrupy for the snapshots) or packages that depend on this one
(python-dateutil and pytz for `tests/datetime`).

## License

hypothesis is MPL-2.0. The extension links the vendored crates
statically, so the script installs the license files of the crates built
for it (`cargo tree -e normal`) under
`usr/share/licenses/hypothesis/vendor/CRATE/`. They add MIT (absorbing
the `MIT OR Apache-2.0` crates) and Unicode-3.0 (`unicode-ident`).
