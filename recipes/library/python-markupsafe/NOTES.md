# library/python-markupsafe

- Upstream: https://markupsafe.palletsprojects.com/ (https://github.com/pallets/markupsafe)
- Releases: https://pypi.org/project/MarkupSafe/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Build

pip installs with `--ignore-installed`, so a toolchain that already has
MarkupSafe does not leave the package empty.

## Tests

Upstream's tests do not run; the script only checks `escape()` from the
staged tree. The reason is not recorded.
