# library/passim

- Upstream: https://github.com/hughsie/passim
- Releases: https://github.com/hughsie/passim/releases
- Source: GitHub release asset.
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/passim

## Build

Meson defaults without installed tests. Two packages: `library/passim`
(libpassim, which fwupd links, with its GIR, typelib and D-Bus interface)
and `system/passim` (passimd, its unit, D-Bus activation and policy, the
CLI, web assets, translations (`devel/gettext`) and the `passim` account).

The account comes from upstream's sysusers.d file. `/var/lib/passim` comes
from `StateDirectory=`; the sample `HELLO.md` upstream installs into it is
dropped, as Arch does. `/etc/passim.conf` only lists the defaults commented
out, and passimd runs without it, so it ships in `/usr/share/doc/passim`.

## Tests

`meson test`: the self test, and the integration test, which runs passimd
on a python-dbusmock system bus and fetches from it over HTTPS on loopback
(the recipe allows IP sockets).

The `passim download` test runs the CLI, whose libsoup session asks GIO
for a proxy resolver; glib-networking's GNOME resolver reads
`org.gnome.system.proxy` and GLib aborts when no schemas are compiled.
Toolchains run no triggers, so the script compiles the toolchain's schemas
(GLib's and `apps/gsettings-desktop-schemas`) into a private
`GSETTINGS_SCHEMA_DIR`.
