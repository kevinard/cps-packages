# library/libpaper

- Upstream: https://github.com/rrthomas/libpaper
- Releases: https://github.com/rrthomas/libpaper/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libpaper.html

Version 2.3.0 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 2.2.8.

## Build

The script writes `/etc/profile.d/libpaper.sh` setting `PAPERSIZE=a4`,
preserved on upgrade. The book's per-user `~/.config/papersize` is left
out: it is user configuration, not package content.

The recipe publishes `library/libpaper` (the library, header,
documentation, section 5 man page) and `apps/libpaper-tools` (`paper`,
`paperconf`, the profile script and their man pages).

## Tests

`make check` runs upstream's 21 tests in `tests/`, in a second,
test-only configuration of the source (`$build-check`). Each test runs
`make install` into a scratch directory and has `paper` read a
`paperspecs` it writes to that directory's sysconfdir, which works only
when libpaper is built with `--enable-relocatable` and the sysconfdir
lies under the prefix (`tests/run-test`; README.md says so). With the
book's `--sysconfdir=/etc`, `run-test` prints "cannot run test" and
exits 0, so every test would pass without running: this is what the
book means by "does not work with the standard installation location".
The test configuration uses `--sysconfdir=/usr/etc --enable-relocatable`;
the shipped build keeps `/etc` and is not relocatable (which also keeps
the library under the MIT license, README.md).
