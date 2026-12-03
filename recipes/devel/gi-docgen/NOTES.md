# devel/gi-docgen

- Upstream: https://gitlab.gnome.org/GNOME/gi-docgen
- Releases: https://pypi.org/project/gi-docgen/
- Source: PyPI's source distribution.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#gi-docgen

canopa-linux had not finished this package, so it had no published build
to take library dependencies from (`docs/blfs-migration.md`).

## Tests

Plain `pytest` runs the upstream suite.

## Workarounds

The `dot` renderer test needs registered Graphviz plugins, and build
toolchains do not run Graphviz's plugin trigger. The script links the
installed plugins into a private `GVBINDIR` and runs `dot -c` there.
