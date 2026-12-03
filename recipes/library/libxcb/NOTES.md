# library/libxcb

- Upstream: https://xcb.freedesktop.org/ and https://gitlab.freedesktop.org/xorg/lib/libxcb
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's archive on xorg.freedesktop.org. `www.x.org/pub`
  redirects to plain HTTP, which CPS refuses (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libxcb.html

## Build

The script sources `/etc/profile.d/xorg.sh` from
`devel/xorg-build-config` and, as the book does, configures
`--without-doxygen` and runs `make` with `LC_ALL=en_US.UTF-8`. The
protocol code is generated from `devel/xcb-proto` with `libxslt`.
canopa-linux's `chown` of the documentation directory is gone: CPS
builds run unprivileged and manifests name owners.

## Tests

`make check` runs the Check-based suite (`library/check`). The
canopa-linux script also grepped a test log that only its VM wrapper
wrote; that check was removed.
