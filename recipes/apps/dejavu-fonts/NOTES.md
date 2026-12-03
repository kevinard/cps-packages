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

## License

`LICENSE`: the Bitstream Vera license, the Arev fonts license (Vera's
text with Tavmjong Bah's names, not on the SPDX list), public-domain
DejaVu changes and TeX Gyre math extensions, and the AMSFonts 2.2 notice
for the Euler Fraktur glyphs in `DejaVuMathTeXGyre.ttf`. The script
installs `LICENSE`.
