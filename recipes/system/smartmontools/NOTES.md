# system/smartmontools

- Upstream: https://www.smartmontools.org/
- Releases: https://sourceforge.net/projects/smartmontools/files/smartmontools/
- Source: SourceForge download path
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/smartmontools.html

## Build

Installs a systemd preset, `90-canopa-smartd.preset`, that disables `smartd.service`, so the service ships disabled. The script checks that `$DESTDIR/var` holds no files and removes it; the service creates those directories at runtime.

The manifest requires `curl` and `gnupg2` for `update-smart-drivedb`,
which downloads the drive database with `curl` and verifies its signature
with `gpg`.

## Tests

The book says there is no test suite. The script runs upstream's
`make check`, which checks the syntax of the built-in and the source
drive database with the built `smartctl -P showall`. Nothing is skipped.
