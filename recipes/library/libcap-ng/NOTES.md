# library/libcap-ng

- Upstream: https://github.com/stevegrubb/libcap-ng
- Releases: https://github.com/stevegrubb/libcap-ng/releases (tags)
- Source: GitHub's tag archive, as Arch uses. Upstream stopped publishing
  tarballs on people.redhat.com after 0.8.5.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libcap-ng

## Build

The tag archive has no `configure`: `autogen.sh` (which also creates the
`NEWS` file automake wants) runs under `build/autotools`.

Two packages: `library/libcap-ng` (libcap-ng, libdrop_ambient, headers,
`.pc`, the aclocal macro, man pages 3 and 7) and `system/libcap-ng-tools`
(`filecap`, `netcap`, `pscap`, their completions and man pages), as this
tree splits `library/libcap` and `system/libcap-tools`. Arch ships them in
one package.

The Python bindings (Arch's `python-capng`) are not built: they need SWIG,
which is not packaged, and nothing uses them. `cap-audit` (eBPF, needs
clang, bpftool and libbpf) stays off, as upstream's default and Arch's.

## Tests

`make check` runs the library and utility tests.
