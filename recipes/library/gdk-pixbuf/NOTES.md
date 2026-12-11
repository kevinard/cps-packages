# library/gdk-pixbuf

- Upstream: https://gitlab.gnome.org/GNOME/gdk-pixbuf
- Releases: https://download.gnome.org/sources/gdk-pixbuf/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/gdk-pixbuf.html#gdk-pixbuf

## Build

The PNG and JPEG loaders are built into the library, the GIF and TIFF
loaders are modules under `usr/lib/gdk-pixbuf-2.0/2.10.0/loaders`, and
`apps/gdk-pixbuf` ships `gdk-pixbuf-thumbnailer` with its
`usr/share/thumbnailers` entry. The toolchain requests libpng, libjpeg and
tiff for them.

Glycin is off (`-D glycin=disabled`). It is upstream's default on Linux:
it replaces these loaders with ones that run each decoder in a bwrap
sandbox, which is a real security gain, and adds formats such as AVIF,
JPEG XL and HEIF. It has no recipe yet. Enabling it later means:

- a `library/glycin` recipe (Meson and Cargo, vendored crates in the
  release tarball), needing lcms2, libseccomp and fontconfig, with
  bubblewrap at run time;
- `-D glycin=enabled` here, which also turns the built-in loaders and the
  thumbnailer off by default;
- checking whether the tests can still run: glycin starts its loaders
  through bwrap, and the build sandbox denies nested user namespaces.

The recipe publishes `library/gdk-pixbuf` (the library, empty loader
directory, GIR data, installed tests and translations) and
`apps/gdk-pixbuf` (the tools). The manifests hard-code the loader binary
version `2.10.0`; the script checks that the `.pc` file's binary version
has the expected form.

The library requires shared-mime-info to identify image formats at
runtime. Its pkg-config file also refers to shared-mime-info for builds.

`apps/gdk-pixbuf`'s `pixbuf-loaders` trigger runs
`gdk-pixbuf-query-loaders --update-cache` on the installed system to
write `loaders.cache`. canopa-linux ran it on the build root, which is
read-only here.

## Tests

`ninja test` runs the upstream suite. The toolchain requests
`system/shared-mime-info`, which the tests need to detect image types.

## Workarounds

Build toolchains do not run triggers, so no loader cache exists at build
time, and neither does shared-mime-info's database. The loaders identify
images through that database, so the script compiles a private copy with
`update-mime-database` and points `XDG_DATA_DIRS` at it for the build and
the tests.

## License

LGPL-2.1-or-later. The installed tests in `apps/gdk-pixbuf`
(`usr/libexec/installed-tests`) are GPL-2.0-or-later.
