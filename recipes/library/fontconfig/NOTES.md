# library/fontconfig

- Upstream: https://www.freedesktop.org/wiki/Software/fontconfig/ (repository: https://gitlab.freedesktop.org/fontconfig/fontconfig)
- Releases: https://gitlab.freedesktop.org/fontconfig/fontconfig/-/releases
- Source: the release tarball from the project's GitLab package registry.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/fontconfig.html#fontconfig

## Build

As the book does, the documentation is not rebuilt (`--disable-docs`);
the shipped man pages and docs are installed directly. The toolchain
requests `devel/python`, which `configure` requires, and `devel/gperf`,
which generates `fcgenericfamily.h`.

The recipe publishes `library/fontconfig` (the library, headers, data,
translations and `/etc/fonts` configuration) and `apps/fontconfig` (the
`fc-*` tools). The files in `/etc/fonts` and the `conf.d` README are
collected with `preserve=#true`; the enabled `conf.d` links are not.

The font cache is not built: empty directories under `/var` are deleted,
since state under `/var` is never packaged.

## Tests

`make check` runs the upstream suite.
