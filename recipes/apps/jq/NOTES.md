# apps/jq

- Upstream: https://jqlang.org/ (repository: https://github.com/jqlang/jq)
- Releases: https://github.com/jqlang/jq/releases
- Source: the release asset of the `jq-1.8.2` tag (`configure` generated,
  `jq.1` prebuilt).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/jq

## Build

Links `library/oniguruma` rather than the vendored copy. `--disable-docs`
skips regenerating the manual, which needs Python modules the tree does not
have; the prebuilt `jq.1` is installed. `libjq` ships in this package, as
in Arch: only jq itself uses it.

## Tests

`make check` runs the jq test suite, the man page examples and the shell
tests. The local-time test uses `Asia/Tokyo` from `system/tzdata`.
