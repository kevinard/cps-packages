# system/dbus

- Upstream: https://www.freedesktop.org/wiki/Software/dbus/ and
  https://gitlab.freedesktop.org/dbus/dbus
- Releases: https://dbus.freedesktop.org/releases/dbus/
- Source: freedesktop.org's D-Bus release directory.
- Book: LFS 13.1-systemd, section 8.78 (D-Bus)

The recipe publishes `library/dbus` (libdbus, headers, `.pc` and CMake
files) and `system/dbus` (the daemon, tools, systemd units, policy files
and the setuid launch helper). The version is 1.16.4, from canopa-linux's
LFS advisory continuation (`docs/lfs-migration.md`).

## Patches

- `0001-skip-sandbox-tcp-cases.patch`: when `DBUS_TEST_SKIP_TCP` is set,
  the test helper in `test/internals/misc-internals.c` skips listen
  addresses that start with `tcp:`, so the Unix listener cases still run.
  Production code is unchanged. Local, test-only.

## Build

- The `messagebus` account comes from the checked-in `dbus.sysusers`,
  installed as `/usr/lib/sysusers.d/dbus.conf`, with a dynamic ID; see
  `docs/accounts.md`. The manifest makes
  `dbus-daemon-launch-helper` setuid (mode 4110, group `messagebus`).
- A `sed` stops `tools/meson.build` from installing `/var/lib/dbus`, and
  the script checks that nothing under `/var` or `/run` remains; the
  package's tmpfiles.d file creates them at boot.

## Tests

`ninja test` runs D-Bus's six core test groups; fatal warnings stay
enabled. The GLib-based groups do not run: GLib is outside the LFS
package set (`docs/lfs-migration.md`).

## Workarounds

- The sandbox denies Internet-family sockets and has no localhost DNS, so
  unless the `FULL_TESTS` option is `1` the script sets
  `DBUS_TEST_SKIP_TCP` and the patch skips the TCP-first address cases.

## Bus implementation

The reference daemon's units are `dbus-daemon.service` (system and user),
and `dbus.service` is a mediated link to them (groups `dbus-system-bus`
and `dbus-user-bus`, priority 10). `system/dbus-broker` links
`dbus.service` to `dbus-broker.service` at priority 20, so installing it
switches the bus, as Arch's `dbus-broker-units` does; `system/canopa-base`
installs it. This package keeps `dbus.socket`, the bus configuration and
policy, and the tools.
