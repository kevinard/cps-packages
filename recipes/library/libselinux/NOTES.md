# library/libselinux

- Upstream: https://github.com/SELinuxProject/selinux
- Releases: https://github.com/SELinuxProject/selinux/releases
- Source: the per-component release asset of the SELinux userspace
  release, the same release as `library/libsepol`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libselinux

## Build

Plain `make`, with `SHLIBDIR=/usr/lib` and `SBINDIR=/usr/bin` for the
merged `/usr`. PCRE2 is the regex backend (upstream's default). No Python
or Ruby bindings: they need SWIG, which the tree does not package (see
`system/policycoreutils/NOTES.md`). The static archive is dropped:
nothing links it, and it would need PCRE2's static libraries. With it
goes libsepol from `libselinux.pc`'s `Requires.private`: only the static
archive and the Python module link libsepol; the shared library loads it
with `dlopen()` when it converts a policy, and the headers include none of
libsepol's. Revision 3.12.1-1 kept the entry, and `pkg-config` then
failed in any toolchain without libsepol, such as Linux-PAM's and
systemd's.

Two packages, as Fedora splits them (Arch ships one):

- `library/libselinux`: `libselinux.so.1`, headers, `.pc`, and the man 3
  and man 5 pages (the policy configuration files it reads).
- `system/libselinux-utils`: `getenforce`, `setenforce`,
  `selinuxenabled`, `getsebool`, `matchpathcon`, `sefcontext_compile`
  and the other query tools, with their man 8 pages.

The split matters because GNU coreutils links libselinux, which puts
`library/libselinux` in `build/base`'s runtime closure
(docs/bootstrap.md, "Build cycles"). The library needs only PCRE2,
already in that closure; `sefcontext_compile` links libsepol, which stays
out of it with the utilities. This recipe builds after `build/base`, like
libcap and OpenSSL, and coreutils requests `library/libselinux` with
`bootstrap=#true`.

Without `/etc/selinux/config` and a loaded policy, `is_selinux_enabled()`
returns 0 and the SELinux-aware programs that link the library behave as
they did without it.

## Tests

`make test` runs upstream's unit tests and `test_policy_open.py`
(`devel/python`). Most tests replace libselinux functions with
`-Wl,--wrap`, which LTO bypasses, so the library builds with
`-ffat-lto-objects` and the tests link without LTO; the shipped library
still links with LTO. One test links `libsepol.a` from
`../../libsepol/src`, as in upstream's repository, which a symlink to
`library/libsepol`'s archive provides, and some run the utilities, so the
tests run with `LD_LIBRARY_PATH` set to the build tree.
