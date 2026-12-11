# library/sord

- Upstream: https://gitlab.com/drobilla/sord
- Releases: https://download.drobilla.net/
- Source: the author's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/sord

## Build

The recipe publishes `library/sord` and `apps/sord` (`sordi`,
`sord_validate` and their man pages). PCRE2 is requested so that
`sord_validate` checks string patterns, as Arch builds it. The reference
documentation is disabled: it needs Doxygen and Sphinx.

## Tests

`meson test` runs the whole suite.
