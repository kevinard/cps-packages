# system/canopa-base

The `system/canopa-*` packages compose an installation in three layers:

- `system/canopa-base`: boot and base system, the same on every machine.
- A role on top of it: `system/canopa-desktop` or `system/canopa-server`.
- Hardware: `system/canopa-cpu-{intel,amd}`, `system/canopa-gpu-{intel,amd,nvidia}`
  and `system/canopa-vm-guest`, or `system/canopa-hw-generic` for all of them
  (installer and live images, unknown machines).

`system/canopa-laptop` is one concrete machine, the Dell XPS 9315.

This package holds what every Canopa installation needs, with no network
manager and no vendor firmware or microcode: a UEFI, systemd-boot boot
with a Btrfs root, optionally on LUKS2 and LVM, and the UKI tools.
The system and user buses run dbus-broker, as on Arch
(`system/dbus/NOTES.md`, Bus implementation).
`library/libbpf` is here because systemd loads it with `dlopen()`, so
no generated dependency brings it, and without it unit settings such as
`RestrictFileSystems=` and `SocketBindDeny=` do nothing.

`system/chrony` is the time client of every role, with authenticated
servers (`system/chrony/NOTES.md`), and `system/wtmpdb` keeps the login
history (`library/wtmpdb/NOTES.md`).

People administer the machine through `sudo`, since `root` has no password
on a new image: `system/sudo-rs`, or the classic `system/sudo` of
canopa-extra where an image asks for it. `system/kbd` has the `loadkeys`
that `systemd-vconsole-setup` runs for `KEYMAP=` in `/etc/vconsole.conf`;
without it the console stays on the US layout. `system/man-db` brings the
manual and a pager. There is no editor: the server role adds one, and on a
desktop the user picks it.

Service policy is systemd presets. `system/systemd` makes it default-off
(`99-default.preset`: `disable *`) and adjusts upstream's own list
(`85-canopa.preset`); a package that turns units on ships a
`50-canopa-*.preset`, which sorts first and so wins. Presets apply at
first boot, when systemd runs `preset-all` on an image without a machine ID,
and when CPS installs a package that declares `preset` for a unit. A role
added to an existing system does not enable the units of packages already
installed; run `systemctl preset --preset-mode=enable-only UNIT...` for them.
