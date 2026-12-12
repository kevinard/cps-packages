# library/cups

- Upstream: https://openprinting.github.io/cups/ (repository: https://github.com/OpenPrinting/cups)
- Releases: https://github.com/OpenPrinting/cups/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/pst/cups.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/cups

## Patches

- `0001-fix-temporary-queues-regression.patch`: two upstream commits on
  the 2.4 branch (issue #1751) that fix a 2.4.20 regression in
  `create_local_printer`, which broke the temporary queues the GTK print
  dialog and `lp -d` create for IPP Everywhere printers. Drop it with
  2.4.21. Arch carries the same commits.

Arch's Fedora-derived `cups-freebind.patch` and `guid.patch` are not
applied, and its statedir patch is replaced by `--with-rundir=/run/cups`.

## Build

Configured as Arch does: GnuTLS, Avahi for DNS-SD, PAM, D-Bus, libpaper,
libusb, systemd socket activation, raw printing, unlimited log size, docs
under `/usr/share/cups/doc` for the web interface. Kerberos is off
(`--disable-gssapi`), as on Arch, where krb5 is not a build dependency.

The scheduler runs filters as the `cups` account (`--with-cups-user=cups
--with-cups-group=cups`, a dynamic ID from `cups-sysusers.conf`, which
also adds it to `lp` as Arch's 209 account is). `SystemGroup` is
`root wheel`.

The recipe publishes `library/cups` (`libcups`, `libcupsimage`, headers,
`cups-config` in `devel`, the message catalogs) and `system/cups`
(`cupsd`, backends, filters, `lp*` and `cups*` commands, systemd units,
`/etc/cups` and `/etc/pam.d/cups`). `system/cups` does not require
`apps/cups-filters`, which requires it; install both for printing. The
desktop file opens the web interface with `xdg-open`, as on Arch.

## Tests

`make check` runs the unit tests and `test/run-stp-tests.sh` (basic
level), which starts a private scheduler on loopback port 8631, hence the
`socket:inet` allowance.
The expected-error count excludes the USB backend diagnostic because the
build sandbox provides no usbfs.

## Workarounds

`make install` creates directories with the `cups` group and user, which
the sandbox lacks, so the install passes the builder's own account; the
manifests set root ownership. cupsd repairs `/etc/cups` ownership to its
group when it starts. `/var/spool/cups`, `/var/cache/cups` and
`/var/log/cups` come from `cups-tmpfiles.conf`; `/run/cups` is created by
cupsd.

## Services

The manifest declares `preset` for cups.service, cups.socket and cups.path (system/cups), so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.
