# library/serd

- Upstream: https://gitlab.com/drobilla/serd
- Releases: https://download.drobilla.net/
- Source: the author's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/serd

## Build

The recipe publishes `library/serd` and `apps/serd` (`serdi` and its man
page). The reference documentation is disabled: it needs Doxygen and
Sphinx, which the tree does not have.

## Tests

`meson test` runs the whole suite.
