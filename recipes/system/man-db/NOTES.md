# system/man-db

- Upstream: https://www.nongnu.org/man-db/
- Releases: https://download.savannah.gnu.org/releases/man-db/
- Source: download-mirror.savannah.gnu.org, Savannah's own download host.
- Book: LFS 13.1-systemd, section 8.79 (Man-DB)

## Build

The `configure` options follow the book, including `--disable-setuid`
and `--disable-cache-owner`, and also name the systemd unit and
tmpfiles.d directories.

No package ships files under `/var`. Upstream's tmpfiles.d file for
`/var/cache/man` also has age and exclusion rules, which a declared
tmpfiles file may not hold, so it runs at boot from
`systemd-tmpfiles-setup.service`. The checked-in `man-db-state.conf`
(`d /var/cache/man 0755 root root -`) is the declared rule that CPS
applies when it creates state offline.

## Tests

`make check` runs the upstream suite.
