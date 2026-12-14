# system/filesystem

- Upstream: this tree (https://github.com/kevinard/cps-packages)
- Releases: none
- Source: the checked-in `os-release` and `canopa-filesystem.conf`.

The directory layout every image starts from: the top-level directories,
the merged-`/usr` links (`bin`, `sbin`, `lib`, `lib64` and `usr/sbin`
point into `/usr`), `/usr/lib/os-release` with its `/etc/os-release`
link, and the tmpfiles.d rules for the `/var` skeleton.

## Build

`/var` is a shared subvolume and no package ships files there, so
`canopa-filesystem.conf` creates `/var/cache`, `/var/lib`, `/var/log`,
`/var/spool` and `/var/tmp`, and the `/var/run` and `/var/lock` links, at
boot. The manifest declares it with `tmpfiles`.

It also creates `/run/lock`, the target of the `/var/lock` link (#40).
`system/systemd` is built with `-Dcompat-sysv-interfaces=false`, which
drops upstream's `tmpfiles.d/legacy.conf`, the only other file that
created it; `system/lvm2` locks under `/run/lock/lvm`. The mode is
upstream's `0755 root root`, as in `legacy.conf`, which Fedora ships.
Debian uses `1777` so unprivileged programs can take lock files there;
nothing in the tree needs that, and a service that does can create its
own subdirectory with tmpfiles.d.

`system/glibc` and `build/minimal` require this package, so it is part of
the compiler loop and requests `build/base` with `bootstrap=#true`; see
`docs/bootstrap.md`.
