# devel/secilc

- Upstream: https://github.com/SELinuxProject/selinux
- Releases: https://github.com/SELinuxProject/selinux/releases
- Source: the per-component release asset, the same release as
  `library/libsepol`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/secilc

## Build

`secilc`, `secil2conf`, `secil2tree` and `secilcheck` link
`libsepol.so`. The Makefile builds the man pages with `xmlto`, which the
tree does not package; the script runs `xsltproc` with DocBook's man page
stylesheet, which is what `xmlto man` does, so `make` finds the pages
up to date. `docbook-xml` maps the pages' DocBook 4.2 DTD to 4.5.

## Tests

`make test` compiles `test/policy.cil`, then compiles and optimizes
`test/opt-input.cil` and compares its decompiled form (with
`devel/checkpolicy`) to `test/opt-expected.cil`.
