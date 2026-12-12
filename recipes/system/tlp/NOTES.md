# system/tlp

- Upstream: https://linrunner.de/tlp
- Releases: https://github.com/linrunner/TLP/releases
- Source: GitHub tag archive.
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/tlp

## Build

Shell and Perl scripts; `make` only substitutes paths. Arch's settings:
`TLP_SBIN=/usr/bin`, systemd units, no SysV or elogind files. Two packages:
`system/tlp` and `system/tlp-pd` (the power profiles daemon that answers on
the power-profiles-daemon bus names, plus `tlpctl`). tlp-rdw (the
NetworkManager radio wizard) is not built; it is not on the list.

TLP reads user settings only from `/etc/tlp.conf` and `/etc/tlp.d/`, and
warns when `tlp.conf` is missing, so the all-comments `tlp.conf`, the
`tlp.d` README and template ship there, preserved. `/var/lib/tlp` (saved
radio state) comes from tmpfiles.d.

tlp-pd claims the power-profiles-daemon bus names, so it must not be
installed next to power-profiles-daemon. tlpctl's `--print-completion` needs
python-shtab, which is optional and not required.

## Tests

None run: `unit-tests/` drives real batteries and sysfs.

## Services

The manifest declares `preset` for tlp.service, and tlp-pd.service in system/tlp-pd, so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.
