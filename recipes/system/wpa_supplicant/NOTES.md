# system/wpa_supplicant

- Upstream: https://w1.fi/wpa_supplicant/ (repository: https://w1.fi/cgit/hostap/)
- Releases: https://w1.fi/releases/
- Source: upstream's release directory. Arch builds the signed git tag.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/basicnet/wpa_supplicant.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/wpa_supplicant

## Build

`wpa_supplicant.config` is the build `.config`: Arch's option set (nl80211,
wired and MACsec drivers, the EAP methods, WPS, P2P, mesh, DPP, SAE, the new
D-Bus interface, OpenSSL with `DEFAULT@SECLEVEL=1` for old enterprise
networks) without `CONFIG_PCSC` and `CONFIG_SMARTCARD`, which add
pcsc-lite and OpenSSL engine support for SIM-card EAP, and without
`CONFIG_EAPOL_TEST`, which builds the whole tree with `-Werror` (Arch
patches that out) for the `eapol_test` debugging tool, not packaged here. NetworkManager
drives wpa_supplicant over D-Bus; the D-Bus activation file starts
`wpa_supplicant.service`.

Arch's patches are not applied: they relax TLS defaults further, turn off
`-Werror` for `eapol_test`, add `IgnoreOnIsolate` and reload support to the
units, and change two nl80211 driver behaviors. The upstream units and D-Bus files
are installed as they are.

The man pages are prebuilt in the tarball (regenerating them needs
docbook-utils); `wpa_priv.8`, `wpa_gui.8` and `eapol_test.8` are dropped
since those programs are not built.

## Tests

The release tarball has no test suite: hostap's `tests/` (hwsim) are only in
git and need the `mac80211_hwsim` kernel module.
