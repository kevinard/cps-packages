# library/mesa

- Upstream: https://mesa3d.org/ and https://gitlab.freedesktop.org/mesa/mesa
- Releases: https://archive.mesa3d.org/
- Source: Mesa's release archive. The other sources are Meson
  subproject inputs that the build would otherwise download: the
  Vulkan-Profiles commit archive from GitHub and 30 Rust crates from
  crates.io, at the versions Mesa's wrap files name.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/mesa.html#mesa

The recipe follows the BLFS development book's Mesa 26.2.7
(docs/blfs-migration.md); canopa-linux built 26.1.7.

## Patches

- `0001-mesa-add-xdemos-5.patch`: BLFS's patch. Adds the `glxinfo` and
  `glxgears` demos and their manual pages to Mesa's build. Not
  applicable upstream (BLFS's own addition).

## Build

- The book's options: X11 and Wayland platforms, all video codecs, no
  Valgrind, no libunwind. The drivers are named rather than `auto`, as
  Arch names them, limited to those x86_64 hardware and hypervisors use:
  Gallium r300, r600, radeonsi, nouveau, virgl, svga, llvmpipe, softpipe,
  iris, crocus, i915 and zink; Vulkan amd, intel, intel_hasvk, swrast,
  nouveau (NVK) and virtio (Venus). `auto` left out svga (VMware guests),
  zink (Mesa runs OpenGL on NVK through zink for recent NVIDIA GPUs) and
  virtio. d3d12 needs DirectX-Headers, which the tree does not package.
- The `device-select` Vulkan layer orders GPUs on hybrid laptops, so
  applications pick the display GPU unless told otherwise (Arch ships it).
- No network: the wrap sources are copied into
  `subprojects/packagecache`, `meson subprojects download` unpacks them
  with every proxy variable pointed at a dead port (`127.0.0.1:9`) so a
  cache miss fails instead of downloading, and `meson setup` runs with
  `--wrap-mode=nodownload`.
- The toolchain requests `devel/bison` and `devel/flex`: `meson setup`
  needs a yacc.
- After the first build, the script enables `-Dbuild-tests=true` and
  rebuilds; the installed files come from that tree.
- `library/libva` requests Mesa with `bootstrap=#true` (Mesa links libva,
  and libva's GLX support needs Mesa); see docs/bootstrap.md.
- Two packages: `library/mesa` (drivers, libraries, headers, `drirc.d`,
  Vulkan ICD files, documentation) and `apps/mesa` (the `glxinfo` and
  `glxgears` demos and other programs, manual pages).

## Tests

`ninja test` runs the full suite the book configures (105 tests).

## License

Most of Mesa is MIT (`meson.build`, SPDX tags). The built library
adds `SGI-B-2.0` (GLX), `BSL-1.0` (`src/c11` threads), `BSD-3-Clause`
(softfloat), `BSD-2-Clause` (xxHash) and `Apache-2.0` (the installed
Khronos EGL and GLES headers). The SVGA headers are `GPL-2.0 OR MIT`,
taken as MIT, and the Rust crates NVK builds in all offer MIT.
`apps/mesa` holds `glxgears` and `glxinfo`, which are MIT.
