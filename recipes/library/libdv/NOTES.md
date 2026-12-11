# library/libdv

- Upstream: https://libdv.sourceforge.net/
- Releases: https://sourceforge.net/projects/libdv/files/libdv/
- Source: SourceForge's download redirector, upstream's release location.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libdv

## Build

The shipped 2006 `configure` still works, so the recipe does not
`autoreconf` (Arch does). GTK, XVideo and SDL display support are
disabled, so `playdv` is not built. `library/libdv` holds the library;
`apps/libdv-tools` holds `encodedv`, `dubdv`, `dvconnect` and their man
pages.

## Tests

`make check` runs but upstream defines no tests.
