# system/dbus-broker

- Upstream: https://github.com/bus1/dbus-broker
- Releases: https://github.com/bus1/dbus-broker/releases
- Source: the GitHub release asset, which bundles the c-util subprojects.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/dbus-broker

## Patches

- `0001-test-sockopt-loosen-verification-of-stale-pidfds.patch`: newer
  kernels return stale pidfds where older ones refused, which fails
  `test-sockopt`. Upstream commit (David Rheinsberg, 2025-09-04), after
  v37; Arch carries it.

## Build

Meson as Arch configures it: audit and libcap-ng support, man pages
(`rst2man` from `library/python-docutils`), `-Dlinux-4-17=true`. The
`system-console-users` list adds `greeter`, the account the tree's greetd
runs its greeter as, to Arch's display manager accounts.

dbus-broker replaces dbus-daemon as the bus; it reads the bus
configuration, policy and service files that `system/dbus` ships, uses its
`dbus.socket` units, and leaves `dbus-send`, `dbus-monitor` and the
session tools to it, so the package requires `system/dbus`.

Selecting the bus: Arch splits the `dbus.service` aliases into
`dbus-broker-units` and `dbus-daemon-units`, which conflict. This tree
uses a CPS mediated link instead: the package ships
`usr/lib/systemd/{system,user}/dbus.service` as symlinks to
`dbus-broker.service`, mediated in the groups `dbus-system-bus` and
`dbus-user-bus` with priority 20. The highest priority installed provider
wins and `cps mediator set` overrides it, so installing this package makes
dbus-broker the bus, as Arch's default. No `preset` is declared:
`dbus-broker.service`'s `[Install]` section only aliases `dbus.service`,
which the mediated link already does, and the user unit cannot be preset.

### Split needed in system/dbus

For the mediated link to install, `system/dbus` must stop shipping
`dbus.service` as a regular file (today the two packages conflict on
`usr/lib/systemd/system/dbus.service` and `usr/lib/systemd/user/dbus.service`):

1. Install dbus-daemon's units as `dbus-daemon.service`:
   `mv usr/lib/systemd/{system,user}/dbus.service` to
   `usr/lib/systemd/{system,user}/dbus-daemon.service` in the script.
2. Ship the aliases as mediated links in `system/dbus`'s manifest, with a
   lower priority:

   ```kdl
   symlink "usr/lib/systemd/system/dbus.service" target="dbus-daemon.service"
   mediate "usr/lib/systemd/system/dbus.service" group="dbus-system-bus" priority=10
   symlink "usr/lib/systemd/user/dbus.service" target="dbus-daemon.service"
   mediate "usr/lib/systemd/user/dbus.service" group="dbus-user-bus" priority=10
   ```

3. Keep `dbus.socket`, its `sockets.target.wants` links and
   `multi-user.target.wants/dbus.service` (it resolves through the alias to
   whichever bus is selected) in `system/dbus`.

Fedora names dbus-daemon's unit `dbus-daemon.service` the same way. Until
that change, `system/dbus-broker` cannot be installed next to `system/dbus`.

## Tests

`meson test` runs the unit and bus tests except `File System Helpers`
(`test-fs`), which lists `/` and expects `bin`, `dev`, `etc`, `lib`,
`proc`, `run`, `sys`, `tmp`, `usr` and `var` in it; the build sandbox's
root lacks some of them.
