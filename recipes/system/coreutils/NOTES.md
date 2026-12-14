# system/coreutils

- Upstream: https://www.gnu.org/software/coreutils/
- Releases: https://ftp.gnu.org/gnu/coreutils/
- Source: ftp.gnu.org.
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section
  8.61 (Coreutils) to this recipe, but the recipe predates the LFS import
  and builds its own way.

## Build

Coreutils is part of the compiler loop (`build/base`'s runtime closure),
so it requests `build/base` with `bootstrap=#true`; see
`docs/bootstrap.md`.

Each utility is its own program (#18). The multi-call binary
(`--enable-single-binary=symlinks`) is gone, and there is no single-binary
variant: with one binary, every `true` or `cat` loads the libraries of all
utilities, and every utility shares one `/proc/PID/exe`. `arch`,
`hostname`, `kill` and `uptime` are installed from here, so
`system/util-linux` disables its `kill`. Only the programs, `libstdbuf.so`
and the manual pages are installed (`install-exec install-man`).

Optional features (#29), as Arch enables them:

- ACL and xattr (`library/acl`, `library/attr`): `cp -a`, `cp -p`, `mv`
  across file systems and `install` keep POSIX ACLs and extended
  attributes such as `security.capability`, and `ls -l` marks files with
  an ACL with `+`. The script fails unless `config.h` defines `USE_ACL`
  and `USE_XATTR`, and checks that `cp -a` keeps an ACL and a `user.`
  attribute.
- libcap: `ls --color` highlights files with capabilities (`ca=`). Only
  `ls` links it.
- GMP: `factor` and `expr` handle numbers of any size quickly.
- OpenSSL: `md5sum`, `sha*sum` and `cksum -a` use libcrypto's hashes, and
  `sort -R` loads it at run time.

acl, attr and gmp are loop recipes, so their requests are ordered.
libcap and OpenSSL are built after `build/base`, so they are bootstrap
requests, and they become part of `build/base`'s runtime closure. Stage 1
takes them from the seed, which has both. A build without them
(`--with-openssl=auto`, libcap detection) still works, but would come out
without the feature.

Left out:

- Translations (`--disable-nls`): build logs and scripts in the loop stay
  in English, and no `devel/gettext` request joins the loop.
- SELinux and SMACK: Canopa ships neither.
- systemd (`--without-systemd`): `who`, `users`, `pinky` and `uptime`
  would read logind sessions instead of utmp, but `library/systemd` would
  pull systemd's build closure into the compiler loop.
- wtmpdb: not packaged.

## Tests

`make check` runs, including the ACL and xattr tests (`system/acl-tools`
and `system/attr-tools` provide `setfacl` and `setfattr`). Tests that
need root, a terminal or an SELinux system skip themselves, and so do
`tests/cp/acl.sh` and `tests/mv/acl.sh`, which need a `bin` user that
build/sandbox's `/etc/passwd` lacks; the script's own `cp -a` check
covers that ground (`tests/ls/acl.sh` and `tests/misc/xattr.sh` run and
pass). gnulib's
`test-chown`, `test-fchownat` and `test-lchown` are taken out of
`gnulib-tests/Makefile`: they change a symlink's group to the second
entry of `getgroups()`, a supplementary group that the sandbox's user
namespace does not map, so the call fails.

## Alternatives

Kevin's design for #19 publishes `system/gnu-coreutils` with the files
and turns `system/coreutils` into a metapackage with `require-any` of
`system/gnu-coreutils` and `system/uutils-coreutils`. That is not done:
`cps recipe order` follows every `require-any` alternative, so the
metapackage would make this recipe follow `system/uutils-coreutils`,
which needs `build/rust`, which needs `build/base`, which needs this
recipe. There is no bootstrap marker for a package dependency.
