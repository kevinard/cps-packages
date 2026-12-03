# library/glib

- Upstream: https://gitlab.gnome.org/GNOME/glib and
  https://gitlab.gnome.org/GNOME/gobject-introspection
- Releases: https://download.gnome.org/sources/glib/ and
  https://download.gnome.org/sources/gobject-introspection/
- Source: GNOME's release server, where both projects publish their
  release tarballs.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/glib2.html

The recipe builds GLib and GObject Introspection (GI) together and
publishes `library/glib` (the libraries, typelibs, `.gir` files and
headers) and `apps/glib` (the tools, with the GSettings schema and GIO
module cache triggers).

## Patches

- `0001-glib-skip-warnings-1.patch`: BLFS's patch. GLib skips log messages
  below the level in `GLIB_LOG_LEVEL`. It is a BLFS addition, not
  submitted upstream. The script unsets the variable before the tests so
  they see GLib's normal output.
- `0002-gobject-introspection-1-86-0-setuptools84-test-mock-1.patch`: GI's
  `test_ccompiler.py` mocks `CCompiler.spawn`, but with setuptools 84's
  distutils the compiler runs through `call`. The patch mocks `call` when
  it exists. canopa-linux carried it; not upstream as of GI 1.86.0.

## Build

GLib and GI depend on each other: GLib's introspection data needs GI's
scanner, and GI builds against GLib. The book builds GLib without
introspection, installs it, builds and installs GI, then rebuilds GLib
with introspection.

The build root is read-only, so the recipe does the same in one script
with a private staged prefix:

1. Build GLib with `-Dintrospection=disabled` and install it into
   `/build/stage`, which is never packaged. `use_stage` rewrites the
   staged `.pc` files to `prefix=/build/stage/usr`, and `PATH`,
   `LD_LIBRARY_PATH` and `PKG_CONFIG_PATH` point at the stage.
2. Build GI against the staged GLib and install it into the stage.
3. Reconfigure GLib with introspection. Meson keeps the pkg-config path
   from the first setup, so it is passed again with `-Dpkg_config_path`.
4. Install the final GLib into the stage again, so GI's tests load the
   new typelibs.
5. Install GLib and GI into `$DESTDIR`.

The staged prefix never reaches the package: the `.pc` files in
`$DESTDIR` keep `prefix=/usr`. A separate GI recipe would need a
bootstrap cycle (GLib without introspection, then GI, then GLib again),
so the tree keeps the book's order inside one recipe.

The toolchain requests python-setuptools, bison and flex for GI's
scanner, and python-docutils for the man pages.

## Tests

- GI's suite runs against the staged typelibs (`GI_TYPELIB_PATH`,
  `XDG_DATA_DIRS`).
- GLib's own suite does not run: it needs shared-mime-info and
  desktop-file-utils, which depend on GLib.
