# library/liboauth

- Upstream: https://liboauth.sourceforge.net/ and https://github.com/x42/liboauth
- Releases: https://sourceforge.net/projects/liboauth/files/
- Source: SourceForge's download host.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/liboauth.html

## Patches

- `0001-liboauth-1-0-3-openssl-1-1-0-3.patch`: BLFS's patch. It ports
  `src/hash.c` to OpenSSL 1.1 and later, whose message digest contexts are
  opaque; liboauth 1.0.3 does not build against them otherwise. Submitted
  upstream (https://github.com/x42/liboauth/issues/9).

## Tests

`make check` runs.
