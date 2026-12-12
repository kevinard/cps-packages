# library/tpm2-tss

- Upstream: https://github.com/tpm2-software/tpm2-tss
- Releases: https://github.com/tpm2-software/tpm2-tss/releases
- Source: the GitHub release asset (a `make dist` tarball with `configure`).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/tpm2-tss

## Build

Configured as Arch does: weak crypto off, the libtpms, SPI-LTT2GO, SPI-FTDI
and I2C-FTDI TCTIs off (their libraries are not packaged), FAPI on (json-c,
curl, libuuid), udev rules as `60-tpm-udev.rules`. Unlike Arch:

- Upstream's default compiler flags stay on (Arch disables them to use
  makepkg's); this tree passes no global flags, so they supply `-O2`,
  fortify, stack protector and full RELRO.
- `--enable-integration` is off: the integration suite needs a TPM
  simulator (swtpm/libtpms or tpm_server), which is not packaged.
- One package, as Arch: the libraries are what systemd and tpm2-tools use.

`configure` installs the `sysusers.d` and `tmpfiles.d` files only when it
finds `systemd-sysusers` and `systemd-tmpfiles`; the script sets their
cache variables instead of putting systemd in the toolchain.

The `tss` account comes from upstream's `tpm2-tss.conf` sysusers file,
declared so it exists before the udev rules and tmpfiles rules that name
it. It owns no packaged file, so it is not in `docs/accounts.md`.

The FAPI keystore and event log directories (`/var/lib/tpm2-tss/system/keystore`,
`/run/tpm2-tss/eventlog`) come from the declared `tpm2-tss.conf`
(`tpm2-tss.tmpfiles`), which holds only the `d` rules a declared file may
have. Upstream's `tpm2-tss-fapi.conf` keeps its ACL (`a+`) and `/sys`
permission (`z-`) rules, without its `d` lines, and is not declared: those
rules run at boot from `systemd-tmpfiles-setup.service`. `make install`
creates the empty directories in `$DESTDIR`; the script removes them.

FAPI reads `fapi-config.json` and its profiles only from `/etc/tpm2-tss`
(`SYSCONFDIR` is compiled in), so they ship there as preserved files,
where Arch ships them too.

## Tests

`make check` runs the cmocka unit tests (FAPI included). It needs the
`openssl` command (`system/openssl`) to decode test event logs, and the
recipe allows Internet sockets: the `tcti-mssim` and `tcti-swtpm` tests
create real TCP sockets and mock only `connect`.
