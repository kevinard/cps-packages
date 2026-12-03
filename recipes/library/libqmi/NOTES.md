# library/libqmi

- Upstream: https://www.freedesktop.org/wiki/Software/libqmi/ and
  https://gitlab.freedesktop.org/mobile-broadband/libqmi
- Releases: https://gitlab.freedesktop.org/mobile-broadband/libqmi/-/tags
- Source: GitLab's archive of the `1.38.0` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libqmi.html

## Build

Bash completion, QRTR support and man pages are off
(`-D bash_completion=false -D qrtr=false -D man=false`); the reason is not
recorded. The script installs the license files of the bundled Gobi API
code next to libqmi's own. It then makes every installed directory mode
755; the reason is not recorded.

The recipe publishes `library/libqmi` (the library, headers, GIR and
typelib) and `apps/libqmi-tools` (`qmicli`, `qmi-network`,
`qmi-firmware-update` and `qmi-proxy`).

## Tests

`ninja test` runs.
