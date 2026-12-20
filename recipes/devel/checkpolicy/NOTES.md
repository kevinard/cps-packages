# devel/checkpolicy

- Upstream: https://github.com/SELinuxProject/selinux
- Releases: https://github.com/SELinuxProject/selinux/releases
- Source: the per-component release asset, the same release as
  `library/libsepol`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/checkpolicy

## Build

`checkpolicy` and `checkmodule` link `libsepol.a` statically, as upstream
intends (they use libsepol internals). The policy dump tools from `test/`
ship as `sedismod` and `sedispol`, as on Fedora and Arch.

## Tests

`make test` runs upstream's round-trip, negative-module,
conditional-count, type-enabled, multiple-declaration, type-alias and
require-alias tests.
