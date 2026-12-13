# apps/canopa

- Upstream: https://github.com/kevinard/canopa
- Releases: none yet. Version 0.1.0 is commit
  `f31ba5b19f17d032556f9be4b0fee4271574f961` (`origin/main`, 2026-12-02),
  the version Canopa's Arch package also calls 0.1.0.
- Source: GitHub's codeload archive of that commit. The portal frontend
  comes from the codeload archive of `kevinard/xdg-desktop-portal` commit
  `5272cf5b` and the official `xdg-desktop-portal-1.22.1.tar.xz` release
  (its fork base), both pinned with the same SHA-256 in Canopa's
  `packaging/forks.json`.
- Arch: Canopa's own `packaging/arch/PKGBUILD.in` (packages `canopa`,
  `canopa-login`, `canopa-oo7`; `canopa-compositor` is
  `apps/canopa-compositor` here).

When moving to a new Canopa commit, also move `apps/canopa-compositor` to
the `niri` commit of the new `forks.json`: `niri-ipc` and
`canopa-niri-protocol` here come from that commit, and the Shell speaks
the protocol of the compositor it ships with.

## Patches

- `0001-link-the-polkit-bridge-first.patch`: `crates/canopa-polkit/build.rs`
  printed polkit-agent-1's pkg-config link flags before the static
  `canopa_polkit_bridge` archive. rustc links with `--as-needed`, so the
  linker dropped GLib and polkit before reaching the archive that needs
  them, and the lib test target failed to link. The patch prints the link
  flags after the archive. Not upstream; it belongs in kevinard/canopa.

## Build

Bindgen uses the resource headers from Canopa's Clang toolchain.

The script is the PKGBUILD's `build()` and `package()`:

- `cargo build --workspace --bins --release`, offline, with the crates from
  `canopa-0.1.0-vendor.tar.gz` (`sources.sh`, `tools/cargo-vendor.sh`).
  `Cargo.lock` pins Canopa's forks of Iced, winit, exwlshelleventloop,
  reis and Niri's `niri-ipc`/`canopa-niri-protocol` as git dependencies;
  `cargo vendor` vendors them, but the archive's `config.toml` only
  replaces crates.io, so the script appends a source replacement for each
  locked git source. `scripts/cargo.sh` (a free-space guard) is not used.
- `canopa-keyring-prompter` is compiled from `packaging/keyring/*.c`
  against gcr 3 (`gcr-ui-3`, `library/gcr`).
- `scripts/build-xdg-portal-compat.py` checks both portal archives against
  `forks.json`, merges the release's `gvdb` and `libglnx` subprojects into
  the fork and builds `src/xdg-desktop-portal` with Meson
  (`--libexecdir=/usr/lib`). Flatpak is not in the tree, so the Flatpak
  interfaces are left out (`auto`); GeoClue (`library/geoclue`, sys group)
  enables the Location portal.
- `scripts/install-system.py` stages the three components into `DESTDIR`,
  and the manifests split them: `apps/canopa` (programs, user units,
  portal descriptors, the private frontend `/usr/lib/canopa/xdg-desktop-portal`
  behind the `/usr/lib/canopa/portal-frontend` wrapper, guides),
  `apps/canopa-login` (greetd integration) and `apps/canopa-oo7` (oo7
  integration). Arch's optional dependencies (stasis, niri, NetworkManager,
  BlueZ, poppler, geoclue, accountsservice, avahi...) are not required.

The frontend does not replace `apps/xdg-desktop-portal`: a systemd user
drop-in points `xdg-desktop-portal.service` at the wrapper, which runs the
patched frontend in Canopa sessions and `/usr/lib/xdg-desktop-portal`
otherwise. Both that fallback and the frontend's icon and sound validators
(`LIBEXECDIR/xdg-desktop-portal-validate-*`) assume Arch's
`libexecdir=/usr/lib`, so `apps/xdg-desktop-portal` must install there too.

`/etc` holds only what the programs read nowhere else: the lock screen's
`/etc/pam.d/canopa-lock` and the `canopa-oo7` PAM fragment (this tree's
libpam has no vendor directory), `/etc/canopa/greeter.kdl` (the greeter
reads that path or built-in defaults), and canopa-oo7's
`/etc/xdg/xdg-desktop-portal/canopa-portals.conf`, which overrides
`apps/canopa`'s `/usr/share` routing with the oo7 Secret portal. All are
preserved configuration. `canopa-lock` is rewritten for this tree's split
`system-auth`/`system-account`/`system-password` stacks; Arch's version
includes `system-auth` for every phase.

`apps/canopa-login` creates the `canopa-greeter` system account
(sysusers.d, dynamic ID) and its home `/var/lib/canopa-greeter`
(tmpfiles.d). It owns no packaged file, so it is not in `docs/accounts.md`.

## Tests

The `--workspace` gate of `scripts/check.sh`: `cargo test --workspace
--all-targets --no-fail-fast` in the dev profile under `dbus-run-session`,
with `CARGO_INCREMENTAL=0`: the dev profile turns incremental compilation
on, and its cache next to the release tree filled the 20 GiB `/build`
that builds had when scratch was in RAM.

The suite exercises the desktop's run-time dependencies, so the toolchain
carries what Arch's `canopa` depends on for them:

- `system/xkeyboard-config`: the keymaps of the Shell, Settings and lock
  screen tests.
- `system/pipewire` and `library/libpulse`: the audio tests start a
  private `pipewire` and `pipewire-pulse` and drive them with `pactl` and
  `pw-metadata`.
- `library/at-spi2-core` and `apps/gsettings-desktop-schemas`: the AT-SPI
  tests start `at-spi-bus-launcher` and `at-spi2-registryd` on a private
  bus. The launcher aborts without compiled GSettings schemas, and build
  toolchains do not run GLib's schema trigger, so the script compiles
  them into `/build/schemas` (`GSETTINGS_SCHEMA_DIR`).
- `library/gst-plugins-good`: the Files playback tests play WebM and WAV
  fixtures.
- `library/python-gobject`: the AccountsService, polkit and screencast
  fixtures are Python scripts on GIO.
- `apps/inter-fonts` and `apps/dejavu-fonts`: the layout tests measure
  text in the theme's Inter, and the shaping test asks for DejaVu Sans.
- `system/tzdata`: the launcher's time-zone lookup.
- `system/ca-certificates`: the wallpaper downloader builds its reqwest
  client with the system roots, even for its loopback test server.

The tests run with `LC_ALL=en_US.UTF-8`: the script's `C.UTF-8` makes
Canopa format times in 24 hours, and the Notify tests expect the default
English format. The wallpaper tests download from a loopback HTTP server,
so the recipe allows `socket:inet` and `socket:inet6`.

The script runs the tests of canopa-notify, canopa-portal and
canopa-shell apart, with `--test-threads=1`, because some of them race
each other when run in parallel:

- Some Notify and Shell tests select French for the whole process while
  holding a lock, and others read the language without that lock (a time
  formatted `09:05` in place of `9:05 AM`, a French logind notice, a page
  whose localized labels change its size).
- The portal's `unread_buffer_is_bounded_and_peer_closure_is_distinct_from_would_block`
  closes one end of a socket pair and expects EOF; a child that another
  test forks at that moment keeps a copy of that end until it execs, and
  the read sees "would block".

The script raises the soft open-file limit to the hard one. Files lets a
transfer hold a quarter of the soft limit in selected sources, and ten
integration tests select 4000 files: under systemd's default soft limit
of 1024 they fail with "Too many selected sources are waiting".

All tests run with `target/release` on `PATH`: the Shell's Retry test
relaunches the notifications provider, which it looks up as
`canopa-notify` on `PATH` when the test binary has no sibling of that
name.

Skipped:

- Four wall-clock budgets that a loaded shared builder misses:
  `restarting_a_killed_keep_both_destination_restore_preserves_newer_files_and_cleans_stages`
  (Files, 500 restorations within a budget; took 21.9 s),
  `installed_apps_hover_view_path_does_not_rebuild_every_entry_widget`
  (Shell, 50 ms),
  `installed_apps_hover_render_path_does_not_rebuild_large_entry_list`
  (Shell, 25 ms; took 57 ms) and
  `video_uses_the_opened_file_for_paused_frames_seeks_rewind_and_owner_drop`
  (Files, 8 s per step of GStreamer decoding and seeking a WebM). The
  video test passed in seven tries and failed once under a full stage-2
  build, stuck at "Paused, 0 ns, no seek in flight, no error" when its
  8 s ran out, which points at a slow decoder rather than an error.

Canopa's script builds the portal frontend with `-Dtests=disabled`; the
base release's suite runs in `apps/xdg-desktop-portal`, and the fork's
four changes are exercised by Canopa's native acceptance scripts
(`scripts/test-*-portal.py`), which need a running session.

## License

Canopa is `MIT OR Apache-2.0`; the Shell and Settings link `niri-ipc`
(`GPL-3.0-or-later`), and the portal frontend is `LGPL-2.1-or-later`.
The binaries link the vendored crates statically, so the script installs
Canopa's inventory of them (`usr/share/canopa/dependency-attributions.md`,
identical to `docs/dependency-attributions.md`) and the license files of
the crates built (`usr/share/licenses/canopa/vendor/CRATE/`).
`dependency-attributions.py --notices` is not used: for crates without a
license file it copies the `.crate` from Cargo's registry cache, which a
vendored build lacks. The expressions are the AND of the crates' licenses,
reduced to one choice where a crate offers several; `apps/canopa-login`'s
covers the `canopa-greeter` crate graph.
