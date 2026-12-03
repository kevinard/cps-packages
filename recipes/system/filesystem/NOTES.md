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

`system/glibc` and `build/minimal` require this package, so it is part of
the compiler loop and requests `build/base` with `bootstrap=#true`; see
`docs/bootstrap.md`.
