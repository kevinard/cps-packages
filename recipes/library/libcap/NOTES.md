# library/libcap

- Upstream: https://sites.google.com/site/fullycapable/ and
  https://git.kernel.org/pub/scm/libs/libcap/libcap.git
- Releases: https://cdn.kernel.org/pub/linux/libs/security/linux-privs/libcap2/
- Source: kernel.org's CDN.
- Book: LFS 13.1-systemd, section 8.28 (`docs/lfs-packages.tsv`)

## Build

As LFS does, the script deletes the install line for the static library
from `libcap/Makefile` and builds with `lib=lib`. The recipe publishes
`library/libcap` (the libraries, headers and man pages) and
`system/libcap-tools` (`capsh`, `getcap`, `setcap`, `getpcaps`).

## Tests

`make test` runs.
