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

Upstream has a suite (`tests/`, run by `make check`) that is not run
yet: the book says it does not work with the standard installation
location.
