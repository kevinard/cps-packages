# Bringing the LFS packages into this tree

The completed LFS 13.1-systemd build in
[canopa-linux](https://github.com/kevinard/canopa-linux) supplies the build
commands, reviewed file inventories, source hashes, and upstream test
results for the first base system. The initial conversion uses commit
`d86dcc6` of that repository. Recipes here are independent of that checkout:
they fetch their own pinned upstream sources and build with CPS.

## First batch

| LFS package | Recipe here | Upstream version |
| --- | --- | --- |
| `system/zlib` (section 8.6) | `library/zlib` | 1.4 |
| `system/m4` (section 8.14) | `devel/m4` | 1.4.21 |
| `system/sed` (section 8.34) | `system/sed` | 4.10 |
| `system/diffutils` (section 8.62) | `system/diffutils` | 3.12 |
| `system/patch` (section 8.71) | `devel/patch` | 2.8 |

The four GNU source archives retain the SHA-256 digests recorded by LFS.
Zlib moves from the book's 1.3.2 to 1.4, which includes the fixes listed in
the recorded advisory `sa-13.1-104`. Each recipe declares the upstream
archive URL, size, and digest; its epoch is the upstream archive's release
timestamp.

The scripts unpack the read-only sources into the writable build directory
and install into `$DESTDIR`. They need neither the LFS VM staging helpers
nor a mutable installed toolchain. The GNU packages use the existing
`build/seed-kernel` layer for Perl in their tests. Tests run as CPS's
unprivileged builder, so the LFS `chown` and `su tester` commands are gone.
Generated Info indexes are omitted; the prebuilt upstream Info and manual
pages use CPS's documentation facets. GNU translations stay disabled, as
in the existing core utilities, until the gettext build tools are packaged.

M4 also uses a header-aware link probe for
`posix_spawn_file_actions_addchdir`: Glibc exposes that name as an alias to
the `_np` symbol. Gnulib's symbol-only configure check otherwise selects a
recursive replacement, which the upstream spawn tests expose. The probe
lets configure choose its correctly renamed replacement; the tests remain
enabled.

Build and check the batch after the existing base packages are published:

```sh
tools/build.sh devel/m4 devel/patch library/zlib system/diffutils system/sed
tools/check.sh --distfiles
tools/image.sh
```

Every recipe runs its upstream `make check` before installation. The build
driver also repeats each build with `--check-reproducible`, signs its
attestation, archives the inputs, and publishes the resulting bundle to
the local development repository. Build logs and bundles live under
`.cache/logs/` and `.cache/bundles/`.
Upstream skips for unavailable locales and platform features remain in
those logs; unexpected test failures stop the build.

The refreshed stage-0 seed includes the external utilities used by these
suites, including `pwd`, `mkfifo`, `seq`, and `tee`. A seed created before
the current `stage0/seed.sh` must be rebuilt with `tools/build.sh --reseed`.

## Next batches

Continue the [bootstrap roadmap](bootstrap.md): package libcap and
Bubblewrap, then the compiler and its prerequisites, and finally replace
the seed with `build/base`.

GMP, MPFR, and MPC need a toolchain transition before their recipes can be
composed together. The current `build/seed-c` already owns the host's
`libgmp`, `libmpfr`, and `libmpc` paths. A toolchain that requests both that
seed and their new Canopa packages would have conflicting file owners.
The same restriction applies to the seed's compression libraries,
including zlib. Publishing a library built with the seed is useful now;
using that library as an input to another build needs the seed's overlapping
runtime files factored out or a source-built toolchain. The seed also needs
a C++ compiler before the LFS GMP configuration can be reproduced in full.

Keep boot policy, image profiles, and acceptance tests in `canopa-linux`.
Its ext4/GRUB LFS boot is evidence for those package builds; Canopa's
Btrfs/systemd-boot images still follow this repository's own integration
and boot requirements. Review the recorded LFS advisory audit when bringing
over each remaining package rather than freezing the book's versions.
