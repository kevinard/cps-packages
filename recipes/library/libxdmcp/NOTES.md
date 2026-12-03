# library/libxdmcp

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libxdmcp
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's release archive on `xorg.freedesktop.org`.
  `https://www.x.org/pub/` redirects to plain HTTP, which CPS refuses
  (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libXdmcp.html#libXdmcp

## Tests

`make check` runs upstream's `test/Array` test. The script then checks
that `test/Array` was built, so an empty test run cannot pass.
