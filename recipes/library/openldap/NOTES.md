# library/openldap

- Upstream: https://www.openldap.org/
- Releases: https://www.openldap.org/software/download/OpenLDAP/openldap-release/
- Source: OpenLDAP's release directory. `blfs-systemd-units-20251204.tar.xz`
  is BLFS's own systemd units tarball, from `www.linuxfromscratch.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/server/openldap.html#openldap

The patch and version come from the BLFS development book; canopa-linux
built 2.7.0.

## Patches

- `0001-openldap-2-7-2-consolidated-1.patch`: BLFS's consolidated patch,
  from Armin K. and Debian. Moves the database directory to
  `/var/lib/openldap`, the PID, args and `ldapi` socket files to
  `/run/openldap`, installs `slapd` in `sbindir` instead of `libexecdir`,
  and installs the libraries with mode 755. BLFS specific. It touches
  `Makefile.in` files, so the script reruns `autoconf`.

## Build

- The book's configuration (OpenSSL, Cyrus SASL, modular backends and
  overlays, no SQL or WiredTiger backend) except `--disable-debug`: the
  book turns off `LDAP_DEBUG`, but `test065-proxyauthz` needs its
  `CACHING BIND` log messages, so upstream logging stays on and every test
  can run.
- The `ldap` account (ID 83, as BLFS assigns it) comes from
  `usr/lib/sysusers.d/openldap.conf`; the manifest gives it
  `slapd.conf`, `slapd.ldif` and `slapd.d` instead of the book's
  `groupadd`, `useradd` and `chown`. See docs/accounts.md.
- `/var/lib/openldap` is created at boot by `tmpfiles.d/openldap.conf`,
  and `/run/openldap` by the book's `slapd.conf` tmpfiles file. The
  installed `/var` is removed; no package ships files under `/var`.
- The book's `slapd` unit, `/etc/default/slapd` and tmpfiles file are
  installed directly from the units tarball: its Make target runs
  `systemd-tmpfiles` against the running root even with `DESTDIR` set.
- Two packages: `library/openldap` (libraries, backend and overlay
  modules, headers, documentation, sections 3 and 5 of the manual) and
  `system/openldap` (clients, `slapd`, configuration, schemas, the
  systemd unit, sections 1 and 8).

## Tests

`make test` runs the full server suite, which takes about an hour
because of deliberate delays.

## Workarounds

The tests run `slapd` and connect to it on loopback, so the recipe
allows `socket:inet` and `socket:inet6`.
