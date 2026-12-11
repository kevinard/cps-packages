# apps/foot

- Upstream: https://codeberg.org/dnkl/foot
- Releases: https://codeberg.org/dnkl/foot/tags
- Source: Codeberg's archive of the tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/foot

## Build

Meson with Arch's `-Dterminfo-base-name=foot-extra`: ncurses already
ships the `foot` entries, and foot's own newer ones install as
`foot-extra` and `foot-extra-direct` in `apps/foot-terminfo`, as Arch
splits them. Grapheme clustering uses utf8proc. The `foot-server`
systemd user units go to `/usr/lib/systemd/user`, named explicitly so the
build needs no `systemd.pc`.

Arch builds foot with profile-guided optimization, training it in a
headless Sway session. The tree has no Sway, so this is a plain release
build.

`foot.ini`, which Meson installs to `/etc/xdg/foot`, is the commented-out
default configuration; foot runs without it, so it moves to
`/usr/share/doc/foot/foot.ini` as an example.

utmp logging goes through the libutempter helper when it is installed
(upstream's Linux default; Arch lists libutempter as optional).

## Tests

`meson test` runs foot's unit tests.
