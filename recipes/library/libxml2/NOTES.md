# library/libxml2

- Upstream: https://gitlab.gnome.org/GNOME/libxml2
- Releases: https://download.gnome.org/sources/libxml2/
- Source: GNOME's release server. The second source,
  `xmlts20130923.tar.gz`, is the W3C XML Conformance Test Suite from
  https://www.w3.org/XML/Test/.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libxml2.html#libxml2

## Build

- Built with `-Dhistory=enabled` (readline history in `xmllint`) and
  `-Dicu=enabled`. Any library that links libxml2 must be rebuilt when
  ICU's soname changes (ICU 79 in this tree; docs/blfs-migration.md).
- The script deletes the `git describe` block from `meson.build` before
  configuring. Meson would otherwise append `-GIT` and the describe output
  to the version string whenever the source sits inside some git
  checkout.
- The installed `xml2-config` is edited from `--static` to `--shared`, so
  it reports the shared link flags.
- The regenerated API documentation needs gi-docgen and is not built.
- Two packages: `library/libxml2` (library, headers, `.pc` and CMake
  files) and `devel/libxml2-tools` (`xmllint` and the other programs,
  `xml2-config`).

## Tests

`ninja test` runs upstream's suite with the W3C conformance suite
unpacked into the source tree.
