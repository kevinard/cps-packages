# library/networkmanager

- Upstream: https://networkmanager.dev/ (repository: https://gitlab.freedesktop.org/NetworkManager/NetworkManager)
- Releases: https://gitlab.freedesktop.org/NetworkManager/NetworkManager/-/releases
- Source: the release tarball attached to the GitLab release (generated
  man pages included).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/basicnet/networkmanager.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/networkmanager

## Build

The recipe publishes `library/networkmanager` (libnm, its GIR, typelib,
VAPI and headers, and `nm-libnm-helper`) and `system/networkmanager` (the
daemon, its plugins and helpers, nmcli, nmtui, nm-online, the units and
initrd generator, udev rules, D-Bus policy, polkit actions, man pages).
`system/networkmanager` requires `system/wpa_supplicant` (Wi-Fi) and
`system/mobile-broadband-provider-info` (WWAN presets).

Configured as Arch does (PPP for PPPoE and serial modems, with its pppd
plugin; audit records; keyfile plugin, systemd suspend/resume, symlinked
`resolv.conf` by default, iwd support compiled in,
`-Dpolkit_noauth_group=wheel`), except as listed below. The polkit rule
lets local members of `wheel`, Canopa's admin group (`docs/accounts.md`,
#34), change system connections without a password.

- `-Dteamdctl=false -Dovs=false`: no libteam, no Open vSwitch.
- `-Debpf=false -Dclat=false`: no libbpf or BPF compiler; CLAT (464XLAT)
  needs a BPF program.
- `-Dselinux=false`.
- `-Dnm_cloud_setup=false`: Arch's `nm-cloud-setup` is for cloud VMs.
- `-Ddocs=false`: no gtk-doc API manual. The man pages are prebuilt in the
  tarball; `-Dman=true` still runs xsltproc on the settings documentation,
  hence docbook and the catalog workaround.
- `-Dcrypto=gnutls` instead of Arch's NSS, as Fedora and Debian (#35).
  GnuTLS is already in the desktop closure (CUPS and others), so this
  keeps NSS and NSPR out of it. The GnuTLS backend also verifies PKCS#8
  keys and passphrases, where the NSS one accepts any, and it does not
  initialize NSS's global state in every `libnm` caller.
- No connectivity-check URI: Arch points it at archlinux.org.
- Paths of the optional helpers (iptables, nft, dnsmasq, modprobe) are
  given explicitly instead of probed, so they do not depend on the
  toolchain. No dhcpcd or resolvconf: the internal DHCP client and
  systemd-resolved are the defaults.

## Tests

`meson test` inside `dbus-run-session`. The libnm client tests run
against the Python mock service (python-dbus, python-gobject). Tests that
need root or a network namespace skip themselves. The recipe allows IP and
route netlink sockets. It excludes `test-platform-general` and `test-netns`
because those binaries also require generic netlink sockets. The integer
formatting test uses a local name distinct from GLib's assertion macro.

## Workarounds

`networkmanager.tmpfiles` creates `/var/lib/NetworkManager` and
`/etc/NetworkManager/system-connections` (mode 0700, as Arch ships it).
NetworkManager runs without `/etc/NetworkManager/NetworkManager.conf`, so
none is shipped.

## Services

The manifest declares `preset` for NetworkManager.service, NetworkManager-dispatcher.service and NetworkManager-wait-online.service (system/networkmanager), so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.
