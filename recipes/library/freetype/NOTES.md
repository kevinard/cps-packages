# library/freetype

- Upstream: https://freetype.org/
- Releases: https://sourceforge.net/projects/freetype/files/freetype2/
- Sources:
  - The release tarball from the project's SourceForge files, with
    Savannah's download area as the second URL.
  - `freetype-doc-2.15.0.tar.xz` from SourceForge, the HTML documentation
    the book installs.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/freetype2.html#freetype2

## Build

The `sed`s are the book's: they enable the `valid` table validation
module and subpixel rendering. `freetype-config` is installed, and the
documentation tarball goes to `/usr/share/doc`.

HarfBuzz is loaded at run time (`--with-harfbuzz=dynamic`), and the
package does not require `library/harfbuzz`: the BLFS import dropped that
run-time dependency to break the FreeType and HarfBuzz cycle, so images
that need it install HarfBuzz explicitly (`docs/blfs-migration.md`).

canopa-linux fetched the doc tarball with a VM helper (`pkg_source`); the
recipe pins it as a source.

## Tests

Not run yet. The book says there is no test suite, but the Meson build
has one (`-Dtests=enabled`, `tests/`). The recipe builds with Autotools,
which has none, and the suite downloads its test fonts with
`tests/scripts/download-test-fonts.py`.
