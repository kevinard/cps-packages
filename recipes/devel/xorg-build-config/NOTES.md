# devel/xorg-build-config

- Upstream: https://www.linuxfromscratch.org/blfs/
- Releases: https://www.linuxfromscratch.org/blfs/downloads/
- Source: the BLFS 13.1-systemd HTML book tarball from
  linuxfromscratch.org. The configuration it installs is the book's own.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xorg7.html

## Build

There is nothing to compile. A Python script, shared with
`system/blfs-shell-config`, reads the book's HTML and writes:

- `/etc/profile.d/xorg.sh`, which sets `XORG_PREFIX=/usr` and
  `XORG_CONFIG`. The script checks that the book has this block but
  writes fixed content for the `/usr` prefix. Every Xorg recipe sources
  this file.
- `/etc/sudoers.d/xorg`, extracted from the book, mode 0440.
- The book's MIT license notice.

The `/etc` files are collected with `preserve=#true`, so local edits
survive upgrades.

`system/blfs-shell-config` requests this package with `bootstrap=#true`;
the importer broke that cycle there (`docs/bootstrap.md`). The toolchain
requests `apps/zsh`; the reason is not recorded.

## Tests

No upstream suite. The script checks `xorg.sh` with `bash -n` and the
sudoers file with `visudo -c`.
