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

None run. The book says there is no test suite, but upstream's
`make check` checks the drive database syntax with the built
`smartctl`; it is not run yet.
