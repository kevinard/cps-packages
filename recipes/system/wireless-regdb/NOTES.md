# system/wireless-regdb

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/wens/wireless-regdb.git
- Releases: https://www.kernel.org/pub/software/network/wireless-regdb/
- Source: kernel.org's release tarballs.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/wireless-regdb

## Build

Installs the prebuilt, signed `regulatory.db` and `regulatory.db.p7s` in
`/usr/lib/firmware`, which cfg80211 verifies with the kernel's built-in
copy of the maintainer's key. The legacy `regulatory.bin` (for CRDA) is
not installed. Arch's `set-wireless-regdom` helper is left out: `iw reg
set` or NetworkManager set the country.
