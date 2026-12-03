# devel/font-util

- Upstream: https://gitlab.freedesktop.org/xorg/font/util
- Releases: https://xorg.freedesktop.org/archive/individual/font/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7font.html#xorg7-font

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides. The script checks that
`XORG_PREFIX` is `/usr`.

Like every font package, the script deletes any `fonts.dir`,
`fonts.scale` and `encodings.dir` under `/usr/share/fonts`: the
`xorg-font-indexes` trigger of `apps/mkfontscale` generates them on the
installed system.

## Tests

None: the Automake build declares no tests.

## License

`COPYING`: Oracle's MIT notice, Red Hat's (MIT-open-group), the NetBSD
BSD-2-Clause license of `ucs2any.c`, and the Unicode terms for the
`map-*` files (Unicode-3.0). `bdftruncate.c`'s two-clause license
replaces the binary-form clause with a no-endorsement clause; it is
counted as BSD-2-Clause, as Fedora does.
