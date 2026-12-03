# library/libxcrypt

- Upstream: https://github.com/besser82/libxcrypt
- Releases: https://github.com/besser82/libxcrypt/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/libxcrypt.html

## Build

- libxcrypt is in the compiler loop (the runtime closure of `build/base`),
  so it requests `build/base` and `devel/perl` with `bootstrap=#true`; see
  docs/bootstrap.md.
- Configure options as the book gives them: strong and glibc-compatible
  hashes only (`--enable-hashes=strong,glibc`), no obsolete API
  (`--enable-obsolete-api=no`), no static library, no failure tokens.
- The script drops `const` from the `strchr` lines of
  `lib/crypt-sm3-yescrypt.c` and `lib/crypt-gost-yescrypt.c` before
  configuring (the book's command). Both files call
  `strchr ((const char *) intbuf->retval + 3, '$')` and assign the result
  to `char *`. In C23 mode (GCC's default), glibc 2.43 and later define
  `strchr` as a const-preserving macro, so the result is `const char *`,
  and libxcrypt's default `-Werror` turns the discarded qualifier into an
  error. Dropping the cast keeps the result `char *`. 4.5.2 still has
  the cast.
- The flags exported at the top (`-fstack-protector-strong`,
  `-ffile-prefix-map=/build=/usr/src`, build ID, full RELRO) are the LFS
  conversion's common flags.

## Tests

`make check` runs the full upstream suite.
