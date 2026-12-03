# library/polkit

- Upstream: https://github.com/polkit-org/polkit
- Releases: https://github.com/polkit-org/polkit/tags
- Source: GitHub's archive of the `128` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/polkit.html

The script follows the book's page, updated to polkit 128 for BLFS
security advisory sa-13.1-072 (script comment).

The recipe publishes two packages:

- `library/polkit`: the libraries, typelibs and `.gir` files, headers,
  `/usr/lib/polkit-1` (with the setuid `polkit-agent-helper-1`), D-Bus
  configuration, actions, translations and section 5 manual pages.
- `system/polkit`: the tools in `/usr/bin` (setuid `pkexec`), the systemd
  unit, the `sysusers.d` and `tmpfiles.d` files, `/etc/polkit-1` and the
  section 1 and 8 manual pages.

## Build

- Configured as the book does: logind session tracking, PAM, and a fixed
  `polkitd` UID of 27. The script writes a `sysusers.d` file with the
  book's account attributes (UID and GID 27, home `/etc/polkit-1`), so
  every image gets the same account. canopa-linux's `groupadd` and
  `useradd` calls are gone.
- Man pages need the DocBook stylesheets, so the toolchain requests
  `devel/docbook-xml` and `devel/docbook-xsl`.
- `$DESTDIR/var` is removed; the `tmpfiles.d` file creates it at run time.

## Tests

`meson test` runs the unit tests (`test/polkit`) and the JavaScript
authority test (`test/polkitbackend`). Each runs through
`test/wrapper.py`, which bind-mounts `test/data/etc` over `/etc` in a new
user and mount namespace, so the recipe allows `user-namespaces` and the
toolchain requests `system/util-linux` for `mount`. The authority test
gets a private system bus from `library/python-dbusmock` and
`system/dbus`. The wrapper exits 77, a skip, when it cannot set up the
namespace, so the script fails the build when any test was skipped.

The integration tests in `test/integration` (pkexec, dfuzzer, systemd)
are not run: they are tmt plans for a booted, privileged system with a
running polkitd.

## Workarounds

Build toolchains do not run docbook-xml's XML catalog trigger, so the
script points `XML_CATALOG_FILES` at the catalog fragments in
`/usr/share/xml/catalog.d` directly.
