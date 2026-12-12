# apps/tpm2-tools

- Upstream: https://github.com/tpm2-software/tpm2-tools
- Releases: https://github.com/tpm2-software/tpm2-tools/releases
- Source: the GitHub release asset (a `make dist` tarball with `configure`
  and prebuilt man pages, so pandoc is not needed).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/tpm2-tools

## Patches

- `0001-include-openssl-err-h.patch`: includes `openssl/err.h` in
  `lib/object.h`; the PEM macros call `ERR_raise`, which OpenSSL 4.1 no
  longer declares through `pem.h`. Upstream commit c2b2c4e (PR #3627),
  after 5.8; Arch cherry-picks it too.

## Build

Configured as Arch does, with efivar for device path printing. The FAPI
tool `tss2` and its `tss2_*` links ship with the `tpm2_*` tools.

## Tests

`--enable-unit` makes `configure` require every tool the integration suite
uses: a TPM simulator (swtpm or tpm_server), tpm2-abrmd, xxd, ss, shasum,
expect, openssl, Python with PyYAML. Neither a simulator nor tpm2-abrmd is
packaged, so the script answers those probes with cache variables, keeps
the real Python and PyYAML, and runs `make check` with
`TESTS='$(check_PROGRAMS) $(check_SCRIPTS)'`: the cmocka unit tests and
`vendor_tests.sh`, which talks to a Python command TCTI and needs no TPM.
Upstream runs test scripts under `dbus-run-session` for tpm2-abrmd; the
script sets `SH_LOG_COMPILER=bash` instead, so D-Bus is not needed. It
runs `make check-am` rather than `make check`: `Makefile.am` puts the
"you do not have pandoc" error of its dist hook in the recipe of `check`
itself, so `make check` fails after the tests pass whenever pandoc is
missing. `check`'s other prerequisite, `prepare-check`, only copies
integration fixtures.
The integration tests (`ALL_SYSTEM_TESTS`, `ALL_FAPI_TESTS`) do not run;
Arch runs them against swtpm.
