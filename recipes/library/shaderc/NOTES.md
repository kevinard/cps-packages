# library/shaderc

- Upstream: https://github.com/google/shaderc
- Releases: https://github.com/google/shaderc/tags
- Source: GitHub's archive of the `v2026.4` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/shaderc

## Build

Built as Arch does: the `sed`s drop `third_party/` and `examples/` so the
library links the tree's glslang and SPIRV-Tools, and the version string
is written by hand. The recipe ships `libshaderc_shared`, its headers and
`shaderc.pc`/`shaderc_combined.pc` (the static `libshaderc.a` and
`libshaderc_combined.a` are in the `devel` facet). `glslc` is removed from the install:
`devel/glslc` ships it from the same release. `shaderc_static.pc` is
removed as Arch does (it names static libraries the tree does not ship
as such).

## Tests

Not run here. Upstream's tests need googletest, effcee and re2 in
`third_party/` (effcee and re2 are not in the tree) and Arch builds with
`SHADERC_SKIP_TESTS=ON` too. `devel/glslc` runs upstream's whole suite on
an unmodified build of the same release.
