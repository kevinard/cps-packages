# system/iwd

- Upstream: https://git.kernel.org/pub/scm/network/wireless/iwd.git/
- Releases: https://www.kernel.org/pub/linux/network/wireless/
- Source: kernel.org's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/iwd

iwd is a Wi-Fi daemon; NetworkManager can use it instead of
wpa_supplicant (`[device] wifi.backend=iwd`). The package also carries
`iwctl`, `iwmon`, `hwsim` and `ead`, the Ethernet 802.1X authenticator.

## Patches

- `0001` to `0004`: Arch's fixes for the issues reported in
  https://www.openwall.com/lists/oss-security/2026/08/02/2 (a stack
  overflow in 802.11k beacon reports, two out-of-bounds reads in the IE
  parser, a wrong FT MDE comparison). Posted upstream by the reporter; not
  in a release yet. Drop them when a release has them.
- `0005-unit-skip-tests-without-kernel-hashes.patch`: gives four unit
  tests the precheck the others already have, so they skip instead of
  failing when the kernel's crypto API (AF_ALG) is unavailable. Written for
  this tree; not upstream.

Arch also renames the `netdev` group in the D-Bus policies to its own
`network` group. Neither group exists here, so the policy is upstream's:
root only, until an image creates `netdev`.

## Build

Configured as Arch does (`--enable-wired --enable-ofono --enable-hwsim
--disable-tools`, daemons in `/usr/lib/iwd`), except that it builds the
copy of ell that the release tarball bundles instead of a separate
`library/ell`: nothing else here uses ell, and the bundled copy is the
version this release was tested with. The install directories for D-Bus,
systemd units, networkd and modules-load.d are passed to configure, so it
needs no `dbus-1` or `systemd` pkg-config file.

`iwd.service` and `ead.service` declare `preset`. Both keep their state in
`StateDirectory=` (`/var/lib/iwd`, `/var/lib/ead`), so the package ships
nothing under `/var`. `/etc/iwd/main.conf` is optional and not shipped.
Like Arch, the package ships upstream's `80-iwd.link` (keeps the kernel's
interface names for Wi-Fi devices, as iwd recreates them) and the
`pkcs8` modules-load.d file.

## Tests

`make check` runs the unit tests. `system/openssl` is in the toolchain
because the tests make their certificates with the `openssl` tool. The
sandbox has no AF_ALG sockets, so the tests that need the kernel's hashes,
ciphers or keys skip themselves: 181 of 280 pass, 99 skip.
Arch removes `unit/test-storage` from the suite; it passes here.
