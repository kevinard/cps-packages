# library/cyrus-sasl

- Upstream: https://www.cyrusimap.org/sasl/ (repository: https://github.com/cyrusimap/cyrus-sasl)
- Releases: https://github.com/cyrusimap/cyrus-sasl/releases
- Sources:
  - The project's GitHub release asset.
  - `blfs-systemd-units-20251204.tar.xz` from linuxfromscratch.org, the
    book's own systemd units.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/cyrus-sasl.html#cyrus-sasl

## Patches

- `0001-cyrus-sasl-2-1-28-gcc15-fixes-1.patch`: BLFS's patch, from
  upstream pull request 873 (applied upstream). It defines `PROTOTYPES`
  in `configure.ac` and fixes old-style declarations, so the code builds
  with GCC 15. Because it edits `configure.ac`, the script runs
  `autoreconf` (hence `build/autotools`).

## Build

The two `sed`s add missing `<time.h>` includes, as the book does. The
sasldb backend is LMDB, the Sphinx documentation is not rebuilt, and the
legacy HTML documentation is installed as the book does.

The recipe publishes `library/cyrus-sasl` (the library, mechanism
plugins, headers and docs) and `system/cyrus-sasl` (`saslauthd`, the
tools, the systemd unit and `/etc/default/saslauthd`).

The book installs the unit with the units tarball's `make` target, which
runs `systemd-tmpfiles` against the running root even with `DESTDIR`, so
the script installs the three files directly. `/var` is never packaged:
the script removes it, and a tmpfiles file creates `/var/lib/sasl` and
`/run/saslauthd`. Enable symlinks are deleted, so the service ships
disabled.

## Tests

None: there is no `make check` suite. `utils/testsuite` is an optional
program, not built by default, that needs a configured SASL
environment.
