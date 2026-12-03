# apps/twm

- Upstream: https://gitlab.freedesktop.org/xorg/app/twm
- Releases: https://xorg.freedesktop.org/archive/individual/app/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/twm.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

As the book does, the `sed` on `src/Makefile.in` installs the default
configuration under `/etc/X11/app-defaults`. The toolchain requests
`devel/bison`: the build needs a yacc.

## Tests

None: the package has no test suite.

## License

`COPYING`: MIT-open-group (The Open Group), HPND (Evans & Sutherland)
and X11 (The XFree86 Project).
