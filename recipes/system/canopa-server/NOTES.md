# system/canopa-server

The `system/canopa-*` packages compose an installation in three layers:

- `system/canopa-base`: boot and base system, the same on every machine.
- A role on top of it: `system/canopa-desktop` or `system/canopa-server`.
- Hardware: `system/canopa-cpu-{intel,amd}`, `system/canopa-gpu-{intel,amd,nvidia}`
  and `system/canopa-vm-guest`, or `system/canopa-hw-generic` for all of them
  (installer and live images, unknown machines).

`system/canopa-laptop` is one concrete machine, the Dell XPS 9315.

The server role: systemd-networkd, which `system/systemd` disables by
default (`85-canopa.preset`), and OpenSSH. `systemd-resolved`
(upstream's preset) and `chronyd-restricted.service` (`system/canopa-base`)
are on in every role.

Service policy is systemd presets. `system/systemd` makes it default-off
(`99-default.preset`: `disable *`) and adjusts upstream's own list
(`85-canopa.preset`); a package that turns units on ships a
`50-canopa-*.preset`, which sorts first and so wins. Presets apply at
first boot, when systemd runs `preset-all` on an image without a machine ID,
and when CPS installs a package that declares `preset` for a unit. A role
added to an existing system does not enable the units of packages already
installed; run `systemctl preset --preset-mode=enable-only UNIT...` for them.
