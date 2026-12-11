# apps/canopa-compositor

- Upstream: https://github.com/kevinard/niri (branch `canopa/main`), a fork
  of https://github.com/niri-wm/niri; Canopa pins it in
  https://github.com/kevinard/canopa/blob/main/packaging/forks.json
- Releases: none. Take the `niri` commit from Canopa's `packaging/forks.json`
  at the Canopa commit that `apps/canopa` builds.
- Source: GitHub's codeload archive of fork commit
  `6db15b7150183e114663141418c9e44c0880e0b5` (base: niri `0e0d706c`,
  workspace version 26.4.0), the URL and archive that `forks.json` pins; the
  SHA-256 matches its `archive_sha256`.
- Arch: Canopa's own `packaging/arch/PKGBUILD.in` (`package_canopa-compositor`);
  the build and tests follow Arch's niri PKGBUILD.

The version follows Canopa's, as the Arch split package does: 0.1.0 is
Canopa at `f31ba5b1`, whose Shell and Settings speak the
`canopa-niri-protocol` and `niri-ipc` of this same Niri commit. Move this
recipe's pin together with `apps/canopa` whenever `forks.json` changes.

## Build

The crates come from `canopa-compositor-0.1.0-vendor.tar.gz`, which
`sources.sh` writes with `tools/cargo-vendor.sh` from Niri's `Cargo.lock`.
That lockfile pins `smithay` and `smithay-drm-extras` to the
`kevinard/smithay` fork (commit `50c9a795`) as a git dependency; `cargo
vendor` vendors it like any crate, but the archive's `config.toml` only
replaces crates.io, so the script appends a source replacement for each
locked git source.

Cargo builds `niri` with its default features (`dbus`, `systemd`,
`xdp-gnome-screencast`), as `scripts/build-niri.py` does, with
`NIRI_BUILD_COMMIT` set to the fork commit. Bindgen uses Canopa's Clang
and its resource headers to generate the PipeWire bindings.

The install follows `scripts/install-system.py --component compositor`:
`/usr/lib/canopa/niri` and a `/usr/bin/canopa-niri` link, so it never
collides with `apps/niri`. Canopa's `build-niri.py` and its JSON build
receipts are not used: they verify the archive (the recipe pins it) and
hard-code `--jobs 1`. The receipt-derived `compositor-provenance.json` is
not installed; nothing reads it at run time.

## Tests

Arch's niri `check()`: `cargo test --workspace --exclude niri-visual-tests`
(the visual tests are a GTK application), with a private
`XDG_RUNTIME_DIR` and `RAYON_NUM_THREADS=1`. Run with `--release` to reuse
the build's dependencies.

The tests compile an XKB keymap from the rules in `/usr/share/X11/xkb`,
so `system/xkeyboard-config` is in the toolchain; without it every test
that starts a compositor fails with `BadKeymap`, and so do the
`dbus::remote_input::symbols` tests.

## License

Niri is `GPL-3.0-or-later`, Smithay `MIT`. The binary links the vendored
crates statically, so the script installs the license files of the
crates built for it (`cargo tree -p niri -e normal`) under
`usr/share/licenses/canopa-compositor/vendor/CRATE/`, Smithay's
`LICENSE.txt` included. The expression is the AND of those crates'
licenses, reduced to one choice where a crate offers several.
