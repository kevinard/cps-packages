# library/python-cairo

- Upstream: https://github.com/pygobject/pycairo
- Releases: https://github.com/pygobject/pycairo/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#pycairo

## Build

Built with Meson (`--wrap-mode=nofallback`), not pip.

## Tests

`ninja test` runs upstream's tests, which use `library/python-pytest`. canopa-linux ran it through a
private Python prefix and a pytest observer that existed only in its VM;
the recipe now runs it with the tree's `library/python-pytest`, and
installs the license files itself instead of through a VM helper.
