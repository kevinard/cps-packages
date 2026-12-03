# system/busybox

- Upstream: https://busybox.net/
- Releases: https://busybox.net/downloads/
- Source: busybox.net's download directory.

The package is a static BusyBox for rescue shells and initramfs images.
It ships only `/usr/bin/busybox` and a mediated `/usr/bin/sh` link (group
`sh`, priority 10, below Bash's 50). GNU coreutils, grep and util-linux
own the other commands; `busybox --install -s DIR` creates applet links
where a rescue environment wants them.

## Patches

- `CVE-2026-38754.patch`: fixes an out-of-bounds read in ash's
  `ifsbreakup()`. Posted to the BusyBox list
  (https://lists.busybox.net/pipermail/busybox/2026-June/092360.html).
- `CVE-2026-38755.patch`: fixes a stack overflow in ash's `evalfun()` by
  limiting function recursion depth. Posted to the BusyBox list
  (https://lists.busybox.net/pipermail/busybox/2026-June/092354.html).

## Build

The script runs `make defconfig`, applies `busybox.config` on top, runs
`make oldconfig`, and fails if any setting from `busybox.config` did not
survive. `busybox.config` explains each setting:

- `CONFIG_STATIC=y`, so the rescue shell works when the ELF runtime does
  not.
- `tc` is off: it uses the CBQ qdisc API that Linux 6.8 removed from its
  UAPI headers.
- `init`, `linuxrc`, `mdev` and the runit applets are off: Canopa uses
  systemd and udev.
- `CONFIG_FEATURE_SUID` is off: applets that need setuid root are not
  installed setuid.

Because the binary links glibc statically, its content depends on the
toolchain's glibc; it was rebuilt against canopa's glibc when the
bootstrap stages first ran. BusyBox is in `build/base`'s closure:
`system/ncurses-tools` requires it for `/bin/sh` (system/bash would close a
cycle, since bash links ncurses), and Bash links ncurses. So it requests
`build/base` with `bootstrap=#true`, like the compiler loop, and its glibc
comes from the previous build of `build/base`.

## Tests

None run.
