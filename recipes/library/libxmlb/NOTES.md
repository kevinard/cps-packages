# library/libxmlb

- Upstream: https://github.com/hughsie/libxmlb
- Releases: https://github.com/hughsie/libxmlb/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libxmlb.html#libxmlb

## Build

- Built with `-Dgtkdoc=false` and `--wrap-mode=nodownload`, since the
  build has no network.
- Two packages: `library/libxmlb` (library, headers, GIR data, installed
  test data) and `apps/libxmlb-tools` (`xb-tool`, the installed test
  programs in `usr/libexec`, manual pages).

## Tests

`ninja test` runs upstream's suite.
