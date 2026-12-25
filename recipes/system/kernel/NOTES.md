# system/kernel

- Upstream: https://www.kernel.org/
- Releases: https://www.kernel.org/ (the newest stable series) and
  https://cdn.kernel.org/pub/linux/kernel/v7.x/
- Source: `system/kernel-unsigned` plus detached signatures produced outside
  the sandbox by `tools/kernel-sign.sh`.

This recipe publishes the bootable signed Canopa kernel (`system/kernel`).
The kernel itself is compiled in `recipes/system/kernel-unsigned` with the
publisher's public certificate bundle (`canopa-trusted-keys.pem`) embedded
in `.builtin_trusted_keys`, and with modules and `vmlinuz` left unsigned so
both recipes stay reproducible and the private signing key never enters a
build sandbox.

## Build and signing workflow

1. Build `system/kernel-unsigned` (which also builds `devel/kernel-devel`
   and `devel/vmlinux-h`):
   ```sh
   tools/try.sh system/kernel-unsigned
   # or publish it via tools/canopa-tools.sh build system/kernel-unsigned
   ```
2. Sign the unsigned modules and `vmlinuz` outside the sandbox and pin the
   resulting detached-signature archive, `kernel-VERSION-signatures.tar.zst`.
   No URL serves it, so it is checked in next to this recipe, and the
   previous release's archive is removed. Commit it with the recipe:
   ```sh
   tools/kernel-sign.sh sign --repin
   # or against an unpublished try bundle:
   tools/kernel-sign.sh sign --bundle .cache/try/system-kernel-unsigned/bundle --repin
   ```
   `tools/kernel-sign.sh` accepts a PEM key file (`--key`, defaulting to the
   local staging key in `.cache/keys/kernel-staging.key`), a `pkcs11:` URI
   for HSM-backed keys, or an external signer program (`--signer`) using the
   same `CPS_SIGNER_PROTOCOL=1` interface as canopa-tools' `livepatch-build.sh`.
3. Build `system/kernel` (and `system/kernel-initrd`, which follows every
   `system/kernel` version):
   ```sh
   tools/try.sh system/kernel
   ```

Inside the sandbox, this recipe:

- Checks that the signature archive matches `modules.order` 1-to-1.
- Appends every detached PKCS#7 module signature (SHA-512) with `scripts/sign-file -s`
  from `devel/kernel-devel`, verifies `xfs.ko` with both `modinfo` and
  `openssl cms -verify` against the embedded `trusted-keys.pem`, and
  zstd-compresses the signed modules at level 19.
- Attaches the detached Authenticode PE signature to `vmlinuz` with
  `sbattach --attach` from `apps/sbsigntools` and verifies it with `sbverify`
  against the embedded `trusted-keys.pem` (checking each certificate in the
  bundle so multi-cert rotation releases verify cleanly).
- Copies `vmlinux` and `*.ko.debug` from `system/kernel-unsigned` into
  `/usr/lib/debug/lib/modules/RELEASE` under the `debug.symbols` facet
  (`cps facet set system/kernel:debug.symbols=true`).

## Enforcement and lockdown

- The default kernel leaves `CONFIG_MODULE_SIG_FORCE` unset so users can
  enable strict signature enforcement with `module.sig_enforce=1` on the
  kernel command line (`cps kernel livepatch apply-package` checks
  `/sys/module/module/parameters/sig_enforce`). Hardened kernel variants
  will set `CONFIG_MODULE_SIG_FORCE=y`.
- `vmlinuz` carries a PE signature verified by `.builtin_trusted_keys`, so
  staged kernel handover (`kexec_file_load`) works under `lockdown=integrity`
  without weakening lockdown. Checked in QEMU (#12): under
  `lockdown=integrity` the signed `vmlinuz` loads and the matching unsigned
  `system/kernel-unsigned` image fails with `EPERM`; without lockdown both
  load, since `CONFIG_KEXEC_SIG_FORCE` is unset.

## Key rotation

See `recipes/system/kernel-unsigned/NOTES.md` for rotating
`canopa-trusted-keys.pem` via a multi-cert bridge release (for seamless live
`kexec_file_load` across key transitions) or revoking a compromised key via
`CONFIG_SYSTEM_REVOCATION_KEYS`.

## Tests

Signature presence and cryptographic verification run during the build for
both `xfs.ko` (CMS/PKCS#7 + `modinfo`) and `vmlinuz` (`sbverify`).
