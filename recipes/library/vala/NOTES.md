# library/vala

- Upstream: https://vala.dev/ and https://gitlab.gnome.org/GNOME/vala
- Releases: https://download.gnome.org/sources/vala/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/vala.html#vala

The recipe publishes `library/vala` (libvala, its headers and `.pc`
files, the VAPI files, aclocal macros and docs) and `devel/vala` (`valac`,
`vapigen`, `valadoc`, libvaladoc and its doclets, and the private
`libvalaccodegen` under `/usr/lib/vala-0.56`).

## Build

`valac` and libvaladoc link the private `libvalaccodegen` through their
RUNPATH. A library outside the standard directories provides no soname
capability, so it ships in the same package as every user of it:
`devel/vala` holds the compilers, libvaladoc and its doclets. Before
0.56.19-2, `library/vala` held libvaladoc, and its packages required a
`libvalaccodegen` capability nothing provided, which blocked umockdev,
librsvg and the other Vala users. The unversioned `vapigen.pc` belongs to
`library/vala`.

`configure` needs flex, so the toolchain requests `devel/bison` and
`devel/flex`. Graphviz is there for Valadoc.

## Tests

`make check` runs inside `dbus-run-session`; all 1435 tests pass.

## License

LGPL-2.1-or-later. `library/vala` also ships VAPI files under
BSD-2-Clause (`curses.vapi`) and MIT (the SDL2 and `wayland-client`
bindings).
