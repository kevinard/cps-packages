# devel/intltool

- Upstream: https://launchpad.net/intltool
- Releases: https://launchpad.net/intltool/+download
- Source: Launchpad's download for the 0.51.0 release.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/intltool.html#intltool

## Build

The `sed` on `intltool-update.in` is the book's fix for a regular
expression that newer Perl warns about.

## Tests

`make check` runs the upstream suite.
