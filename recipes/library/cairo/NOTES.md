# library/cairo

- Upstream: https://www.cairographics.org/ (repository: https://gitlab.freedesktop.org/cairo/cairo)
- Releases: https://www.cairographics.org/releases/
- Source: cairo's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/cairo.html#cairo

## Build

The recipe publishes `library/cairo` (the libraries, headers and data)
and `apps/cairo` (the programs, such as `cairo-trace`).

## Tests

None: the book says the package has no working test suite.

## License

The library is `LGPL-2.1-only OR MPL-1.1`, with some files MIT or
HPND-sell-variant (`COPYING` says each may still be used under either).
`libcairo-trace.so` and `libcairo-fdr.so` (in `library/cairo`) and the
`cairo-trace` script (in `apps/cairo`) come from `util/` and are
GPL-3.0-or-later.

## Wayland-only

Built with `-D xlib=disabled -D xcb=disabled` under Canopa's Wayland-only policy.
