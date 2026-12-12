# system/thin-provisioning-tools

- Upstream: https://github.com/jthornber/thin-provisioning-tools
- Releases: https://github.com/jthornber/thin-provisioning-tools/tags
- Source: GitHub's archive of the `v1.3.4` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/thin-provisioning-tools

## Build

The crates come from `thin-provisioning-tools-1.3.4-vendor.tar.gz`, which
`sources.sh` writes with `tools/cargo-vendor.sh`. `devicemapper-sys`
generates its bindings with bindgen, so the toolchain has `devel/llvm`
(libclang) and `library/device-mapper` (`libdevmapper.h`);
`BINDGEN_EXTRA_CLANG_ARGS` points libclang at Clang's resource headers.
The `udev` crate links libudev (`library/systemd`).

One binary, `pdata_tools`, with each tool (`thin_check`, `cache_check`,
`era_dump`, ...) a symbolic link to it, installed by upstream's Makefile
with `STRIP=true` so CPS keeps the debug symbols. Arch also enables fat
LTO through `CARGO_PROFILE_RELEASE_*`; the tree builds with upstream's
release profile.

## LVM

`system/lvm2` is configured with `--with-thin=none --with-cache=none`, so
it cannot create or activate thin or cache volumes even with these tools
installed. It needs a rebuild: `--with-thin=internal --with-cache=internal`
and the tool paths (`--with-thin-check=/usr/bin/thin_check`, and likewise
for `thin_dump`, `thin_repair`, `thin_restore`, `cache_check`,
`cache_dump`, `cache_repair`, `cache_restore`), which configure otherwise
looks up on the build machine, with this package in its toolchain or the
paths given explicitly, and `system/lvm2` requiring
`system/thin-provisioning-tools`.

## Tests

`cargo test --all-features`, as Arch: unit tests and the integration tests
that run each tool on metadata files.

## License

The tools are GPL-3.0-only. The expression adds the crates' licenses,
reduced: MIT is offered by almost all of them, `exitcode` is Apache-2.0
only, `devicemapper` and `devicemapper-sys` are MPL-2.0, and
`unicode-ident` adds Unicode-3.0. The script installs the license files of the
vendored crates built into the binary under
`usr/share/licenses/thin-provisioning-tools/vendor/CRATE/`.
