# library/python-jinja2

- Upstream: https://jinja.palletsprojects.com/ (https://github.com/pallets/jinja)
- Releases: https://pypi.org/project/Jinja2/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Build

pip installs with `--ignore-installed`, so a toolchain that already has
Jinja2 does not leave the package empty.

## Tests

Upstream's tests do not run; the script only renders an autoescaped
template from the staged tree. The reason is not recorded.
