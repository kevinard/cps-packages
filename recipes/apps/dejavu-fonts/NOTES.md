# apps/dejavu-fonts

- Upstream: https://github.com/dejavu-fonts/dejavu-fonts
- Releases: https://github.com/dejavu-fonts/dejavu-fonts/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/TTF-and-OTF-fonts.html

## Build

Nothing is compiled: the script copies the release's `.ttf` files into
`/usr/share/fonts/dejavu`, as the BLFS TTF and OTF fonts page describes.

`system/font-cache-config` is a run-time dependency that the BLFS import
dropped to break a cycle; images that need it install it explicitly
(`docs/blfs-migration.md`).

## Tests

None: the package has no test suite.
