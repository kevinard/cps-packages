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
- SELinux (`library/libselinux`, #51): `chcon` and `runcon`, `ls -Z`,
  `id -Z`, the `-Z`/`--context` options of `cp`, `mv`, `install`, `mkdir`,
  `mkfifo` and `mknod`, and `cp --preserve=context`. Without a loaded
  policy libselinux reports SELinux disabled, and the programs behave as
  before. The script passes `--with-selinux` when libselinux's header is
  in the toolchain, and then checks that `config.h` defines
  `USE_SELINUX_SELINUX_H`.

- systemd (`--with-systemd`, #72): `who`, `users`, `pinky` and `uptime`
  read logind's sessions through libsystemd, since nothing maintains
  `/run/utmp` any more. The script passes the option when libsystemd's
  header is in the toolchain, and then checks that `lib/config.h` defines
  `READUTMP_USE_SYSTEMD`.

acl, attr and gmp are loop recipes, so their requests are ordered.
libcap, OpenSSL, libselinux and libsystemd are built after `build/base`, so they are
bootstrap requests, and they become part of `build/base`'s runtime
closure (libselinux brings only PCRE2, already a loop recipe, and
libsystemd only libraries that are there already). Stage 1
takes libcap and OpenSSL from the seed, which has both. The seed has no
libselinux, so stage 1's Coreutils is built `--without-selinux`; stage 2
gets stage 1's libselinux. A build without them (`--with-openssl=auto`,
libcap detection, the libselinux probe) still works, but would come out
without the feature.

Left out:

- Translations (`--disable-nls`): build logs and scripts in the loop stay
  in English, and no `devel/gettext` request joins the loop.
- SMACK: Canopa does not ship it.
- wtmpdb (`--without-wtmpdb`): only `who` would use it, for
  `/var/log/wtmp`, and it would pull SQLite into the compiler loop. `last`
  from `system/wtmpdb` reads the login history.

## Tests

`make check` runs, including the ACL and xattr tests (`system/acl-tools`
and `system/attr-tools` provide `setfacl` and `setfattr`). Tests that
need root, a terminal or an SELinux-enabled system (the `chcon`, `runcon`
and `-Z` tests) skip themselves, and so do
`tests/cp/acl.sh` and `tests/mv/acl.sh`, which need a `bin` user that
build/sandbox's `/etc/passwd` lacks; the script's own `cp -a` check
covers that ground (`tests/ls/acl.sh` and `tests/misc/xattr.sh` run and
pass). gnulib's
`test-chown`, `test-fchownat` and `test-lchown` are taken out of
`gnulib-tests/Makefile`: they change a symlink's group to the second
entry of `getgroups()`, a supplementary group that the sandbox's user
namespace does not map, so the call fails.

## Alternatives

The recipe publishes GNU's files as `system/gnu-coreutils` and
`system/coreutils` as a metapackage (#19) with a `require-any` of
`system/gnu-coreutils`, the default, and `system/uutils-coreutils`.
Recipes and packages keep requiring `system/coreutils`, and toolchains
get GNU. `system/uutils-coreutils` excludes `system/gnu-coreutils`, so
installing either one replaces the other while that one is an automatic
dependency (see `system/uutils-coreutils/NOTES.md`). An image that had the old
`system/coreutils` upgrades to the metapackage and `system/gnu-coreutils`,
with the files moving between them.

`cps recipe order` orders a `require-any` against its first alternative
only (CPS d8866ad), so the metapackage orders after `system/gnu-coreutils`
in this recipe, and not after `system/uutils-coreutils`, whose
`build/rust` needs `build/base` and so this recipe.

The stage 0 seed keeps the host's coreutils under the name
`system/coreutils` (`stage0/split.py`): it only has to satisfy that
requirement until stage 1 builds this recipe.
