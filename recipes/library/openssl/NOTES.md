# library/openssl

- Upstream: https://www.openssl.org/ and https://github.com/openssl/openssl
- Releases: https://github.com/openssl/openssl/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/openssl.html

The recipe takes OpenSSL 4.1.0, newer than the book's, after canopa-linux's
LFS advisory audit (docs/lfs-migration.md).

## Patches

- `0001-system-default-tls-policy.patch`: Canopa's system-wide TLS
  policy in `apps/openssl.cnf`, which installs as `/etc/ssl/openssl.cnf`
  (#23). Not upstream; see "TLS policy" below.
- `0002-x509-quiet-ignored-trust-rejection.patch`: every `openssl x509`
  call checks whether the certificate might verify. A certificate whose
  trust settings leave out some uses (`-addtrust serverAuth`) fails that
  check with a trust rejection, which is ignored, but the two notes about
  it went to the command's output: `-hash` printed three lines, and `-out`
  files started with them. make-ca named local anchors after that output,
  so p11-kit rejected them. The patch drops the notes for the ignored
  rejection and sends other failures' note to stderr. Not upstream yet;
  master still has it (2026-12-31).

## Build

- The book's configuration: `/etc/ssl` as `OPENSSLDIR`, shared libraries,
  zlib loaded at run time (`zlib-dynamic`). `INSTALL_LIBS=` leaves out
  the static libraries and `MANSUFFIX=ssl` keeps the manual pages from
  clashing with other packages', as the book installs them.
- `enable-ec_nistp_64_gcc_128` and `enable-ktls`, as Arch and Fedora
  build (#32). The first turns on the constant-time 64-bit P-224, P-256
  and P-521 code, which needs `__uint128_t`; upstream leaves it off only
  because `Configure` cannot detect that. The second lets
  `SSL_sendfile` and record encryption run in the kernel's `tls` module;
  `Configure` keeps it only if `linux/tls.h` is found.
- No `enable-zstd` or `enable-brotli` (#32): they add RFC 8879
  certificate compression, which nothing in the tree asks for, and
  each would add a library dependency. zlib certificate compression is
  already there through `zlib-dynamic`.
- Two packages: `library/openssl` (libraries, headers, engines and
  providers, `/etc/ssl`, manual pages, documentation) and
  `system/openssl` (the programs; the package requires Perl).
- The distribution compiler flags apply (CONTRIBUTING.md, "Compiler
  flags"), with LTO for the libraries and providers only. The test and
  fuzz programs, about 450 of them, link the static `libcrypto.a`, so
  with LTO each link optimized all of libcrypto again: the first try
  linked 28 programs in 40 minutes on a loaded host. `-ffat-lto-objects`
  keeps regular code next to the LTO data, `make build_libs`
  and `make build_modules` link the libraries and providers with LTO,
  and the rest of `make` links the programs, `apps/openssl` included,
  with `-fno-lto`. The two goals run one at a time: each starts its own
  sub-make, and two at once raced on the generated assembler files.

## TLS policy

`/etc/ssl/openssl.cnf` names an `ssl_conf` section in `[openssl_init]`,
the section `openssl_conf` points to. Its `system_default` section
applies to every `SSL_CTX` an application creates (config(5));
anything the application sets itself still wins. libssl loads the file
at initialisation without the application asking.

- `TLS.MinProtocol = TLSv1.2` and `DTLS.MinProtocol = DTLSv1.2`. The text
  before the dot is ignored, and it is needed: config(5)'s example writes
  `MinProtocol` twice, but a repeated key replaces the earlier one in the
  section, so only the DTLS floor would survive. Checked with 4.1.1: a
  client with `@SECLEVEL=0` and TLS 1.1 as its ceiling reaches the server
  without the prefixes, and has "no protocols available" with them.
- `CipherString = DEFAULT:@SECLEVEL=2`. Level 2 is already the compiled-in
  default and already refuses TLS 1.0 and 1.1; writing it down keeps the
  floor visible. Level 3 would refuse 2048-bit RSA certificates, which
  most of the web still uses.
- `Groups`: OpenSSL's built-in list (`TLS_DEFAULT_GROUP_LIST` in
  `ssl/t1_lib.c`) already puts X25519MLKEM768 and SecP256r1MLKEM768 first.
  Canopa writes the list out, adds SecP384r1MLKEM1024 to the first tuple,
  and drops the SM2 groups. The tuples matter: a server asks, with a
  Hello Retry Request, for a hybrid group the client supports before it
  accepts a classical key share (SSL_CTX_set1_groups_list(3)). Each name
  has a `?` so a build or provider without it skips it instead of
  failing the whole section.
- No `SignatureAlgorithms`: the built-in list already includes ML-DSA.
- No `.include` of an `openssl.cnf.d` directory. The file is preserved
  configuration, so an administrator edits it in place; a drop-in
  directory would only help packages that want to change it, and none do.

The tests read `apps/openssl.cnf` (`test/run_tests.pl`), so they run
under the policy.

## Tests

`make test` runs a selected set of groups: EVP, KDF, ciphers, digests,
X.509 and verification, PKCS#12, CMS, `pkeyutl`, bignum, EC and the
random generator. These cover the cryptographic and certificate code
without Internet-family sockets, which the sandbox denies by default
(docs/lfs-migration.md). `test_ec` covers the `ec_nistp_64_gcc_128` code.

After installing, the script checks the installed `openssl` with the
shipped `openssl.cnf`: `openssl list -disabled` names neither kTLS nor
`ec_nistp_64_gcc_128`, and `s_server` and `s_client` talk over a UNIX
socket. With an ML-DSA-65 certificate and a server that accepts only
SecP384r1MLKEM1024, which the built-in list leaves out, the handshake
succeeds only if the client applied the policy's `Groups`; a client that
lowers itself to `@SECLEVEL=0` with TLS 1.1 as its ceiling must fail with
"no protocols available", which only `TLS.MinProtocol` causes.
A copy of the ML-DSA certificate trusted only for TLS servers checks the
x509 patch: its `-out` file starts with the PEM header, and `-hash`
prints one line.
