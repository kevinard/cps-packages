# apps/encodings

- Upstream: https://gitlab.freedesktop.org/xorg/font/encodings
- Releases: https://xorg.freedesktop.org/archive/individual/font/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7font.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

After the install, the script regenerates `encodings.dir` in
`encodings/` and `encodings/large/` with `mkfontscale`, because the
stock generator sees both the `.enc` files and their `.gz` copies.
libfontenc reads `encodings/encodings.dir`, and the `xorg-font-indexes`
trigger of `apps/mkfontscale` indexes only the font directories, so the
package ships both indexes. Unlike the font recipes, it does not delete
them.

## Tests

None: the Automake build declares no tests.

## License

`COPYING` puts the encoding files in the public domain;
`LicenseRef-Public-Domain` as elsewhere in the tree.
