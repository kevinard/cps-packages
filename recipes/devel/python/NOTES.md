# devel/python

- Upstream: https://www.python.org/
- Releases: https://www.python.org/ftp/python/
- Source: python.org's release directory.
- Book: LFS 13.1-systemd, section 8.54 (`docs/lfs-packages.tsv`)

The tree takes Python 3.15.2 rather than the book's 3.14
(`docs/lfs-migration.md`).

## Build

The recipe publishes `library/python` (`libpython`, the standard library,
headers and data) and `devel/python` (the programs and `/etc/pip.conf`).

Configured as LFS does, with a shared `libpython`, the system expat and no
static `libpython`, but `--with-ensurepip=no`: `ensurepip` skips pip when
the toolchain's Python already has it, which is every stage after the
seed. The script installs pip from the bundled wheel with
`--ignore-installed` instead (commit f640c89). `/etc/pip.conf` is LFS's.

For reproducible output, the script deletes the `.pyc` files the install
wrote and recompiles the standard library serially with one fresh
interpreter, `PYTHONHASHSEED=0`, installed paths (`-s "$DESTDIR" -p /`)
and `checked-hash` invalidation instead of timestamps. The `bad_coding`
and `badsyntax` test files are excluded because they do not compile.

## Tests

The full suite does not run. Twelve offline standard-library suites run
in the build tree (JSON, decimal, struct, str, unicodedata, zlib, bz2,
LZMA, ctypes, hashlib, sqlite3, uuid), followed by a check that `_ssl`,
`_hashlib` and `_uuid` import and that a TLS client context requires at
least TLS 1.2 (`docs/lfs-migration.md`).
