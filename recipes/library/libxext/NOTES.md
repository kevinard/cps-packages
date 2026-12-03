# library/libxext

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libxext
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's release archive on `xorg.freedesktop.org`.
  `https://www.x.org/pub/` redirects to plain HTTP, which CPS refuses
  (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html#xorg7-lib

## Tests

`make check` runs, but this release has no test programs.

## License

`COPYING` has The Open Group's notice (`MIT-open-group`), Digital and
HP notices (`X11`), SGI, Digital/Olivetti and HP notices (`HPND`),
NCD's (`HPND-sell-variant`), Oracle's MIT notice, `ISC`
(`reallocarray`), and documentation notices (`HPND-doc`,
`HPND-doc-sell`) for the installed specifications.
