# library/opencore-amr

- Upstream: https://sourceforge.net/projects/opencore-amr/
- Releases: https://sourceforge.net/projects/opencore-amr/files/opencore-amr/
- Source: the project's SourceForge release files.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/opencore-amr

## Build

`--disable-static`. The example programs Arch enables are not installed
by `make install`, so they are not built.

## Tests

Upstream ships no test suite; `make check` only checks that the build is
complete.
