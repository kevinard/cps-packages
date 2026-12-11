# library/lv2

- Upstream: https://gitlab.com/lv2/lv2
- Releases: https://lv2plug.in/spec/
- Source: the project's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/lv2

## Build

The recipe publishes `library/lv2` (headers, `lv2.pc`, and the
specification bundles under `/usr/lib/lv2`, which hosts read at run
time) and `apps/lv2` (the `lv2_validate` script, which runs
`sord_validate` from `apps/sord`).

`-Dplugins=disabled`: the example plugins are not packaged (Arch ships
them separately). `-Ddocs=disabled`: the documentation needs Doxygen and
Python modules the tree does not have.

## Tests

The header build tests and unit tests run. The data checks are not
configured: they need `codespell`, `serdi`, `sord_validate` and Python's
`rdflib`, and Arch reports the syntax and codespell checks failing on
this release.
