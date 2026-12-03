# library/pango

- Upstream: https://gitlab.gnome.org/GNOME/pango
- Releases: https://download.gnome.org/sources/pango/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/pango.html#pango

## Build

- `--wrap-mode=nofallback` (no bundled subprojects) and
  `-Dintrospection=enabled`, as the book configures it. The manual pages
  are enabled with a second `meson configure`, which needs
  `python-docutils`.
- The toolchain also requests the Cantarell and DejaVu fonts and
  `system/font-cache-config`, build requirements canopa-linux recorded.
- Two packages: `library/pango` (libraries, headers, GIR data) and
  `apps/pango` (`pango-view` and the other programs, manual pages).

## Tests

`ninja test` runs the whole suite. An inline Python check reads
`meson-logs/testlog.json` and accepts a nonzero exit only when the
failures are `test-font-data` and `test-font`, which the book documents
as failing without certain font data. Any other failure, or a result
other than OK, SKIP or EXPECTEDFAIL, fails the build.

## License

Mostly LGPL-2.0-or-later (`COPYING` is the LGPL 2.0; `meson.build` says
2.1+, the headers say 2+). The library also carries ICU (script
iteration from ICU in `pango-script.c`), TCL (color parsing from Tk in
`pango-color.c`), Apache-2.0 (`emoji_presentation_scanner.c`, from
Chromium) and Unicode-3.0 (tables generated from Unicode data). The
tools in `apps/pango` are LGPL-2.0-or-later.
