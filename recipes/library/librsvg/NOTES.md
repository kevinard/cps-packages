# library/librsvg

- Upstream: https://gitlab.gnome.org/GNOME/librsvg
- Releases: https://download.gnome.org/sources/librsvg/
- Source: GNOME's release server. `librsvg-2.63.4-vendor.tar.zst` holds
  the crates that the release's `Cargo.lock` names; `sources.sh` generates
  it reproducibly with `tools/cargo-vendor.sh` (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/librsvg.html

Version 2.63.4 comes from the BLFS development book; canopa-linux built
2.62.3.

## Build

Cargo runs offline: a private `CARGO_HOME` replaces crates.io with the
unpacked vendor directory, and after the install the script checks that
`Cargo.lock` is still the release's. Introspection, the gdk-pixbuf
loader (`pixbuf-loader=enabled`), the Vala API and the gi-docgen documentation are enabled; as the
book does, `doc/meson.build` is edited to install the API documentation
in `usr/share/doc/librsvg-2.63.4`. Cargo and the Rust tests are limited
to two jobs each (`CARGO_BUILD_JOBS`, `RUST_TEST_THREADS`); the reason is
not recorded.

The library links the vendored crates statically, so the script installs
`Cargo.lock` and each crate's `Cargo.toml` and license files under
`usr/share/licenses/librsvg/vendor`.

The recipe publishes `library/librsvg` (the library, gdk-pixbuf loader,
headers, GIR and Vala API, documentation) and `apps/librsvg-tools`
(`rsvg-convert`, its man page and the SVG thumbnailer descriptor).
The loader uses the cache trigger from `apps/gdk-pixbuf`, which also
provides the thumbnailer executable.

## Tests

`meson test --num-processes 1` runs the Rust tests of `rsvg`, `librsvg`,
`rsvg_convert` and `pixbufloader-svg`, and the C API tests. canopa-linux
accepted one known failure, the reference test
`svg1_1_text_text_03_b_svg`, through a Python result checker; that
checker is gone and the suite must pass in full.

## Workarounds

gi-docgen draws diagrams with Graphviz, and build toolchains do not run
Graphviz's plugin trigger. The script links the installed plugins into a
private `GVBINDIR` and runs `dot -c` there.
