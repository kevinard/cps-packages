# library/libplacebo

- Upstream: https://code.videolan.org/videolan/libplacebo
- Releases: https://code.videolan.org/videolan/libplacebo/-/tags
- Source: GitLab's archive of the `v7.387.0` tag, and GitHub's archive of
  the `3rdparty/glad` submodule commit of that tag (the tag archive leaves
  submodules empty).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libplacebo

## Patches

- `0001-link-glslang.patch`: links `libglslang` explicitly; newer
  glslang no longer brings it in through `libSPIRV`. From Arch
  (`fix_glslang_linking.patch`), not upstream.

## Build

Configured as Arch does: Vulkan, OpenGL, glslang, shaderc, lcms2,
libdovi (Dolby Vision metadata) and libunwind; no demos, no D3D11.
xxhash is not in the tree, so libplacebo uses its built-in hash.

The other submodules are replaced by tree packages: the system Vulkan
headers and `vk.xml` (`devel/vulkan-headers`, which `utils_gen.py` finds
under `/usr/share/vulkan/registry`), `devel/fast-float`, and the
`python-jinja2`/`python-markupsafe` packages. glad, the OpenGL loader
generator, is not packaged in the tree, so its pinned submodule commit
is unpacked into `3rdparty/glad`, where `meson.build` puts it on
`PYTHONPATH`; only its generated loader is compiled in.

## Tests

`meson test` runs the unit tests (`-Dtests=true`). The GPU tests run on
whatever Vulkan or EGL device the sandbox offers and skip otherwise.
