# library/editorconfig-core-c

- Upstream: https://editorconfig.org/ (repository: https://github.com/editorconfig/editorconfig-core-c)
- Releases: https://github.com/editorconfig/editorconfig-core-c/tags
- Source: GitHub's archive of the `v0.12.11` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/editorconfig-core-c.html#editorconfig-core-c

## Build

The recipe publishes `library/editorconfig-core-c` (the library, headers,
CMake files and license notices) and `apps/editorconfig-core-c` (the
`editorconfig` tool). Documentation is not built
(`BUILD_DOCUMENTATION=OFF`), and the static library is removed.

The bundled third-party sources carry their own license headers, so
`ini.c`, `utarray.h` and `misc.c` are installed as license notices.

## Tests

None: upstream's tests live in a git submodule that the release
tarball does not include, so CMake disables testing.
