# library/mpdecimal

- Upstream: https://www.bytereef.org/mpdecimal/
- Releases: https://www.bytereef.org/mpdecimal/download.html
- Source: the author's release directory.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/mpdecimal.html

## Tests

`make check_local` runs upstream's local tests. Upstream's `check`
target first downloads the official decimal test files, and the build
has no network.
