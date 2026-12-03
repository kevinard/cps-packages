# library/vulkan-loader

- Upstream: https://github.com/KhronosGroup/Vulkan-Loader
- Releases: https://github.com/KhronosGroup/Vulkan-Loader/tags (the
  `vulkan-sdk-*` tags)
- Source: GitHub's archive of the `vulkan-sdk-1.4.363.0` tag (codeload
  endpoint).
- Source: GitHub's archive of googletest commit
  `f8d7d77c06936315286eb55f8de22cd23c188571`, for the tests.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/vulkan-loader.html#vulkan-loader.
  The version follows the BLFS development book (r13.1-712); see
  `docs/blfs-migration.md`.

## Build

The CMake configure step needs XRandR, so the toolchain requests `library/libxrandr`.
`CMAKE_SKIP_INSTALL_RPATH=ON` follows the book.

## Tests

`ninja test` runs the upstream suite; all 701 tests pass.

## Workarounds

- The book's test step uses `UPDATE_DEPS=ON`, which clones the test
  dependencies with git. The sandbox is offline, so the script
  reconfigures with `UPDATE_DEPS=OFF`, the pinned googletest through
  `GOOGLETEST_INSTALL_DIR`, and the system Vulkan headers from
  `devel/vulkan-headers`.
- `integration.install` installs into a test prefix, and an inherited
  `DESTDIR` would move it into the package, so `integration.find_package`
  fails. The tests run under `env -u DESTDIR`.

## License

Apache-2.0, plus MIT for the bundled cJSON (`loader/cJSON.c`,
`loader/loader_json.c`). Upstream's `LICENSE.txt` covers only the
Apache-2.0 part, and cJSON's notice exists only as the leading
comment of `loader/cJSON.c`, so the script copies that comment to
`usr/share/licenses/vulkan-loader/cJSON-LICENSE`. The other licenses
in `LICENSES/` cover tests, documentation and Windows-only files.
