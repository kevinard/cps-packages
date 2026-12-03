# system/cpio

- Upstream: https://www.gnu.org/software/cpio/
- Releases: https://ftp.gnu.org/gnu/cpio/
- Source: ftpmirror.gnu.org, GNU's mirror redirector.
- Book: BLFS 13.1-systemd, chapter 12 (cpio). The header names no page.

## Build

The `sed` edits are BLFS's workaround for GCC 15's function pointer
prototype checks: they give the `xstat` pointer in `src/extern.h` and
`src/global.c` a full prototype. `--enable-mt` builds `mt`, and
`--with-rmt=/usr/libexec/rmt` uses the `rmt` that `system/tar` installs,
so the package requires `system/tar`. The HTML and text manuals are
generated with `makeinfo` and installed into
`/usr/share/doc/cpio-2.15`, as the book does.

## Tests

`make check` runs the upstream suite.
