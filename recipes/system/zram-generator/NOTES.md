# system/zram-generator

- Upstream: https://github.com/systemd/zram-generator
- Releases: https://github.com/systemd/zram-generator/releases
- Source: GitHub's archive of the `v1.2.1` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/zram-generator

## Build

The tag has no `Cargo.lock` (upstream does not commit one), so the recipe
carries one next to it: `cargo generate-lockfile` on 2026-12-04, with
the newest versions `Cargo.toml` allows. `sources.sh` passes it to
`tools/cargo-vendor.sh`, which writes `zram-generator-1.2.1-vendor.tar.gz`
from it, and the script copies it into the source. Regenerate both
together on an update.

`make NOMAN=1`: the man pages need ronn (Ruby), which the tree does not
package. The Makefile reads the generator and unit directories from
`systemd.pc` (`library/systemd`). Installed: the generator in
`/usr/lib/systemd/system-generators`, `systemd-zram-setup@.service`, and
the example configuration in `/usr/share/doc/zram-generator`.

## Runtime

The package ships no active `zram-generator.conf`, so zram swap is off by
default. `system/kernel` turns zswap on by default
(`CONFIG_ZSWAP_DEFAULT_ON=y`), and in front of zram swap it would compress
pages twice. So the package adds a drop-in to `systemd-zram-setup@.service`,
`10-disable-zswap.conf`, that turns zswap off through `/sys` before the zram
swap starts (#70). The unit runs only for devices that a
`zram-generator.conf` defines: without one, zswap stays on, and removing the
file brings it back at the next boot. This needs no kernel argument, which a
signed UKI would ignore.

## Tests

`make check` (`cargo test`) runs the unit tests and the generator tests
on the fixtures in `tests/`. `tests/test_cases.rs` unshares a user and a
mount namespace before it runs (it mounts a tmpfs over `/proc`), so the
recipe allows `user-namespaces`.

## License

zram-generator and every crate it links offer MIT.
