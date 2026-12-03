# apps/mkfontscale

- Upstream: https://gitlab.freedesktop.org/xorg/app/mkfontscale
- Releases: https://xorg.freedesktop.org/archive/individual/app/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

The package owns the `xorg-font-indexes` trigger. Its script,
`/usr/libexec/canopa/xorg-font-indexes`, is written by the recipe (in
canopa-linux it was an input of the VM) and runs `mkfontscale` in each
X11 font directory: `Type1`, `TTF`, `OTF`, `100dpi`, `75dpi`, `misc` and
`cyrillic`, with the encodings directories when they exist. The package
also owns those directories. Font packages therefore ship no
`fonts.dir`, `fonts.scale` or `encodings.dir`.

`apps/encodings` is a run-time dependency that the BLFS import dropped to
break a cycle; images that need it install it explicitly
(`docs/blfs-migration.md`).

## Tests

None: the Automake build declares no tests.

## License

`COPYING`: MIT (Juliusz Chroboczek, Oracle), MIT-open-group (The Open
Group) and HPND-sell-variant (Red Hat).
