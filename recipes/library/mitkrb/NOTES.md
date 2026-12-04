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

`make -j1 -k check` runs in `src/`, as the book says. `-k` makes every
directory run its tests, and make still exits nonzero when any of them
fails. The sandbox allows loopback inet sockets, for the KDCs, kadmind
and kpasswd servers the Python tests (`k5test.py`) start, and the
`add_key`, `keyctl` and `request_key` syscalls, so the KEYRING ccache
tests (`lib/krb5/ccache/t_cc`, `t_cccol.py`, `tests/t_ccache.py`) run
instead of skipping. Nothing is skipped by the recipe; the suite skips
these groups itself and lists them at the end of the run:

- `t_locate_kdc` and the sn2princ tests: they resolve names in public
  DNS, and the build has no network.
- URI discovery: needs resolv_wrapper, which the tree does not package.
- Socket activation: needs `systemd-socket-activate`, not in the
  toolchain.
- PKCS11 (SoftHSMv2), OTP (Python pyrad), HTTP proxy (Python kdcproxy)
  and the cmocka unit tests: none of these is packaged.
- LDAP KDB: the LDAP KDB module is not built (no OpenLDAP).
