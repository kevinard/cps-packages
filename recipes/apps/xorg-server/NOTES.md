# apps/xorg-server

- Upstream: https://gitlab.freedesktop.org/xorg/xserver
- Releases: https://xorg.freedesktop.org/archive/individual/xserver/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xorg-server.html

## Patches

- `0001-xorg-server-21-1-26-tearfree-backport-1.patch`: the BLFS
  development book's (r13.1-712) backport of the `TearFree` option from
  Xorg master, 22 cherry-picked commits. One memory-leak fix of 21.1.24
  is reverted and master's version picked instead, to avoid a conflict.
  Upstream status: in master.

## Build

Meson with the book's options: `-D glamor=true` and
`-D xkb_output_dir=/var/lib/xkb`. Packages never ship `/var`, so the
recipe adds a tmpfiles.d entry that creates `/var/lib/xkb`. It also
creates `/etc/X11/xorg.conf.d`.

The toolchain requests `library/libxkbfile` and `apps/xkbcomp`; without
them `meson setup` fails.

## Tests

`ninja test` runs the upstream Meson tests.

## License

`COPYING` collects the notices of the whole server tree; each was
matched against the SPDX templates. The OMRON and Data General notice
is an HPND-sell-variant wording with two names. The expression is the
same as `apps/xwayland`'s, which ships the identical `COPYING`.
