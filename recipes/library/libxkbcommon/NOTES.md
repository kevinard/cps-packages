# library/libxkbcommon

- Upstream: https://xkbcommon.org/ and
  https://github.com/xkbcommon/libxkbcommon
- Releases: https://github.com/xkbcommon/libxkbcommon/tags
- Source: GitHub's archive of upstream's `xkbcommon-1.13.2` tag. Upstream
  publishes no release tarball for 1.13.2. The book downloads a tag
  archive of its own copy, `github.com/lfs-book/libxkbcommon`; the two
  archives differ in bytes but unpack to identical trees (checked).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libxkbcommon.html#libxkbcommon

## Patches

- `0001-libxkbcommon-1-13-2-upstream-fix-1.patch`: BLFS's patch, upstream
  commit 75b7da3 ("tools: Fix info on macOS"). `tools/info.c`, new in
  1.13.2, lacks `#ifdef`s and fails to build with the book's options, and
  not only on macOS. Applied upstream.

## Build

- Built with `-Denable-docs=false`.
- The toolchain requests `devel/bison`: `meson setup` needs it.
- The run-time dependency on `system/xkeyboard-config` was dropped to
  break a cycle in canopa-linux's build order; images that need keymaps
  install `system/xkeyboard-config` explicitly (docs/blfs-migration.md).
- Two packages: `library/libxkbcommon` (library, headers, `.pc` files)
  and `apps/libxkbcommon-tools` (`xkbcli` and its helpers in
  `usr/libexec`, manual pages, bash completion).

## Tests

`meson test` runs everything except the `x11` suite.

- The tree has no Xvfb, and the X11 tests error rather than skip without
  an X server, so `--no-suite x11` leaves them out.
- The keysym test compares case mappings with ICU when meson finds
  `icu-uc`. ICU 79 implements a newer Unicode than libxkbcommon's 17.0
  tables (U+0277 now has an uppercase form libxkbcommon does not know), so
  that comparison fails. ICU comes in through other dependencies such as
  libxml2, so a `sed` on `meson.build` makes meson treat it as absent.
  Nothing else in the library uses ICU, and the rest of the keysym test
  still runs.

## License

From `LICENSE` and the files' SPDX tags, the library is MIT, with
`MIT-open-group`, `HPND`, `HPND-sell-variant` and `ISC`
(`src/utils-checked-arithmetic.h`) files. `LICENSE` calls one Digital
notice `LicenseRef-digital-equipment-corporation`; its text matches
SPDX's `HPND` template. The `X11`, GPL and other notices cover test
files only, which are not installed. Some tools compile the library
sources, so both packages use the same expression.
