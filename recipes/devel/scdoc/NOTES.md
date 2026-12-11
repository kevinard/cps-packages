# devel/scdoc

- Upstream: https://git.sr.ht/~sircmpwn/scdoc
- Releases: https://git.sr.ht/~sircmpwn/scdoc/refs
- Source: sourcehut's archive of the tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/scdoc

Not in any group's list: written because foot, fcft, grim, slurp,
swaylock, swayidle, kanshi, wtype, dunst and other Wayland tools
generate their man pages with it.

## Build

`CFLAGS=-O2` replaces the Makefile's `-g` default. `scdoc.pc` goes to
`/usr/share/pkgconfig`, where Meson looks for it.

## Tests

`make check` runs the shell scripts in `test/`.
