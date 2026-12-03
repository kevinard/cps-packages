# library/wayfire

- Upstream: https://wayfire.org/ and https://github.com/WayfireWM/wayfire
- Releases: https://github.com/WayfireWM/wayfire/releases
- Source: the `wayfire-0.11.0.tar.xz` asset of the GitHub release.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/wayfire.html#wayfire.
  The recipe took the BLFS development book's changes (r13.1-712); see
  `docs/blfs-migration.md`.

The recipe publishes `library/wayfire` and `apps/wayfire`.

## Build

The script is still canopa-linux's, with its `TODO(import)` markers. It
takes doctest, yyjson and wlroots from a VM fixture
(`/canopa/bootstrap/wayfire-doctest`) through `PKG_CONFIG_PATH`, checks
their versions, and verifies the source and test results with a VM-only
script under `/canopa/inputs`. The tree has `library/wlroots` and
`library/yyjson`, which the toolchain already requests, but no doctest
recipe, so these steps need replacing; `docs/blfs-migration.md` lists
this as the import's open item. `apps/wayfire-plugins-extra` depends on
this recipe.

Meson uses the system wlroots and the bundled wf-config and wf-touch
subprojects, with XWayland support. The static helper libraries
(`libwftouch.a` and two plugin interface archives) are removed after
installation, and the script installs `wayfire.ini` into
`/usr/share/wayfire`.

## Tests

The upstream unit tests of Wayfire, wf-config and wf-touch are enabled
and run serially. wf-config's locale test needs a locale whose decimal
point is a comma, so the script compiles `fr_FR.UTF-8` with `localedef`
into the source tree and points `LOCPATH` at it.
