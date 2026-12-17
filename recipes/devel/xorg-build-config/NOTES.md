# devel/xorg-build-config

- Upstream: https://www.linuxfromscratch.org/blfs/
- Releases: https://www.linuxfromscratch.org/blfs/downloads/
- Source: the BLFS 13.1-systemd HTML book tarball from
  linuxfromscratch.org. The configuration it installs is the book's own.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xorg7.html

## Build

There is nothing to compile. A Python script reads the book's HTML and writes:

- `/etc/profile.d/xorg.sh`, which sets `XORG_PREFIX=/usr` and
  `XORG_CONFIG`. The script checks that the book has this block but
  writes fixed content for the `/usr` prefix. X11 WSI recipes that still
  source this file use it at build time.
- The book's MIT license notice.

`/etc/sudoers.d/xorg` (and its `visudo` check / `system/sudo` toolchain dep),
along with the unused `apps/zsh` and `system/blfs-shell-config` BLFS-import
toolchain deps, were removed in 13.1-3 because CPS builds run unprivileged in
a sandbox.

The `/etc` file is collected with `preserve=#true`, so local edits
survive upgrades.

## Tests

No upstream suite. The script checks `xorg.sh` with `bash -n`.
