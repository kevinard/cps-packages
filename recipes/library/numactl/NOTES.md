# library/numactl

- Upstream: https://github.com/numactl/numactl
- Releases: https://github.com/numactl/numactl/releases
- Source: GitHub's archive of the `v2.0.19` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/numactl

## Build

`autoreconf -fi` and `./configure`, as Arch does, with `--disable-static`.
The recipe publishes `library/numactl` (`libnuma`, headers, man3) and
`apps/numactl` (`numactl`, `numastat`, `migratepages`, `migspeed`,
`memhog`). `move_pages(2)` is removed: system/man-pages ships it.

## Tests

`make check` runs the suite except `test/bind_range`, which reads the
CPU and node lists from `/sys` (empty in the sandbox). `numademo`,
`move_pages` and `regress` skip themselves on a single-node machine.
