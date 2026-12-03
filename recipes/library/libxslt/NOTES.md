# library/libxslt

- Upstream: https://gitlab.gnome.org/GNOME/libxslt
- Releases: https://download.gnome.org/sources/libxslt/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libxslt.html#libxslt

## Build

- `--without-python`: no Python bindings are built.
- The toolchain requests libgcrypt, which libexslt uses for its crypto
  extension functions.
- Two packages: `library/libxslt` (`libxslt`, `libexslt`, headers, API
  documentation, section 3 manual pages) and `devel/libxslt-tools`
  (`xsltproc`, `xslt-config` and their manual pages).

## Tests

`make check` runs upstream's suite.
