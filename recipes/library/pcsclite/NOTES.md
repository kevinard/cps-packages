# library/pcsclite

- Upstream: https://pcsclite.apdu.fr/ (repository: https://github.com/LudovicRousseau/PCSC)
- Releases: https://pcsclite.apdu.fr/files/
- Source: upstream's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/pcsclite

## Build

The recipe publishes `library/pcsclite` (libpcsclite, libpcsclite_real,
headers) and `system/pcsclite` (pcscd with its socket-activated unit,
polkit policy, the `pcscd` account, pcsc-spy and libpcscspy). Configured
as Arch does (systemd, udev hotplug, polkit, serial readers, system unit).
`/usr/lib/pcsc/drivers` is shipped empty: reader drivers (ccid) install
there; no driver is packaged yet.

`/etc/default/pcscd` (an optional `EnvironmentFile`) goes to
`/usr/share/doc/pcsc-lite/pcscd.default`.

## Accounts

Upstream's `pcscd-sysusers.conf` creates the `pcscd` account the daemon
runs as. It owns no packaged file.

## Tests

None: upstream's test programs (`testpcsc`, `pcsc_demo`) need a reader.
