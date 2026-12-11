# library/libmtp

- Upstream: https://libmtp.sourceforge.net/ (repository: https://github.com/libmtp/libmtp)
- Releases: https://sourceforge.net/projects/libmtp/files/libmtp/
- Source: upstream's SourceForge download, as Arch.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libmtp

## Build

Configured as Arch does (`--with-udev=/usr/lib/udev`): the udev rules,
the hwdb file and the `mtp-probe` helper they call go under
`/usr/lib/udev` in `library/libmtp`, with MTPZ support (libgcrypt). The
`mtp-*` example programs are `apps/libmtp-tools`. Doxygen is not in the
tree, so the API man pages Arch installs are not built.

## Tests

`make check` runs the test program in `util/`.
