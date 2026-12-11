# library/fcft

- Upstream: https://codeberg.org/dnkl/fcft
- Releases: https://codeberg.org/dnkl/fcft/tags
- Source: Codeberg's archive of the tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/fcft

## Build

Meson with Arch's options (`-Dgrapheme-shaping=enabled
-Drun-shaping=enabled`, HarfBuzz and utf8proc) and the man pages
(`devel/scdoc`). SVG glyphs use the bundled nanosvg, upstream's default;
its zlib license is installed beside fcft's. `devel/python` runs the
emoji table generator.

## Tests

`meson test` runs the `fcft` test, which loads DejaVu fonts
(`apps/dejavu-fonts`) through fontconfig. The text-shaping tests need an
emoji font and stay off, upstream's default.
