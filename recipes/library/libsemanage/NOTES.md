# library/libsemanage

- Upstream: https://github.com/SELinuxProject/selinux
- Releases: https://github.com/SELinuxProject/selinux/releases
- Source: the per-component release asset, the same release as
  `library/libsepol`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libsemanage

## Build

Plain `make`. The library links libsepol, libselinux, libaudit and
bzip2. Dropped from the install:

- the static archive: nothing links it;
- `/etc/selinux/semanage.conf`: upstream's file sets only
  `module-store = direct`, the built-in default, and libsemanage treats a
  missing file as all defaults. A policy package that needs other
  settings ships its own;
- `/usr/libexec/selinux/semanage_migrate_store`: a Python script that
  needs the SWIG bindings, which are not built (see
  `system/policycoreutils/NOTES.md`).

The module store lives under `/var/lib/selinux`, created by
`semodule` when a policy is first installed; nothing ships there.

## Tests

`make test` runs the CUnit suite (`library/cunit`) and the regression
programs. The test policies are compiled with `../../secilc/secilc`, as
in upstream's repository, which a symlink to `devel/secilc`'s binary
provides. The regression programs replace functions with `-Wl,--wrap`,
which LTO bypasses, so the library builds with `-ffat-lto-objects` and
the tests link without LTO.
