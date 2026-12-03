# library/libtirpc

- Upstream: https://sourceforge.net/projects/libtirpc/
- Releases: https://sourceforge.net/projects/libtirpc/files/libtirpc/
- Source: SourceForge's short download URL. When CPS sent a `Referer`
  on redirects, these URLs returned an HTML page, and the other
  SourceForge recipes moved to `/project/...` paths. libtirpc was
  already published, so it kept its URL; it downloads again since CPS
  stopped sending the header.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libtirpc.html

Version 1.3.8 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.3.7.

## Build

`--disable-gssapi` builds without GSSAPI (Kerberos) support, as the book
does without MIT Kerberos. `/etc/netconfig` is preserved on upgrade.

## Tests

None run: the book says the package has no test suite.
