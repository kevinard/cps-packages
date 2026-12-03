# library/mitkrb

- Upstream: https://web.mit.edu/kerberos/
- Releases: https://kerberos.org/dist/krb5/
- Source: MIT's release directory on `kerberos.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/mitkrb.html#mitkrb

## Patches

- `0001-mitkrb-1-22-3-openssl4-const-locals-1.patch`: canopa-linux's
  patch. OpenSSL 4 returns `const` pointers from `X509_get_ext` and
  `X509_get_subject_name`, so two locals in
  `src/plugins/tls/k5tls/openssl.c` become `const`. Not upstream as of
  1.22.3. The book's patches for 1.22.2 are not carried: 1.22.3 already
  contains them.

## Build

- The book's configure options: system `com_err` and `ss` from
  e2fsprogs, the bundled verto, DNS realm lookup, no rpath. The book's
  `sed` on `plugins/kdb/db2/libdb2/test/run.test` is kept, although the
  tests do not run.
- The toolchain requests `devel/bison`, which the build needs.
- The empty `/run/krb5kdc` and `/var/lib/krb5kdc` from `make install` are
  removed and recreated at boot by `usr/lib/tmpfiles.d/mitkrb.conf`,
  declared with `tmpfiles` in the tools manifest; no package ships files
  under `/var`.
- `ksu` is setuid root, set by an explicit `file` action in the tools
  manifest.
- Two packages: `library/mitkrb` (libraries, plugins, headers,
  documentation, translations, sections 5 and 7 of the manual) and
  `system/mitkrb` (programs, tmpfiles.d, sections 1 and 8).

## Tests

Upstream has a suite that is not run yet. The book runs
`make -j1 -k check` in `src/`; parts of it need kernel keyring support.
