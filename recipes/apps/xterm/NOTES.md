# apps/xterm

- Upstream: https://invisible-island.net/xterm/
- Releases: https://invisible-mirror.net/archives/xterm/
- Source: invisible-mirror.net, Thomas Dickey's own download site.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xterm.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

As the book does, the script edits `termcap` and `terminfo` so that
Backspace sends DEL (`kbs=\177`), installs the app defaults in
`/etc/X11/app-defaults`, and installs the `.desktop` files.

## Tests

None: the package has no test suite.
