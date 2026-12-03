# devel/glm

- Upstream: https://github.com/g-truc/glm
- Releases: https://github.com/g-truc/glm/tags
- Source: GitHub's archive of the `1.0.3` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/glm.html#glm

## Build

Header-only. As the book does, the script copies `glm/` to
`/usr/include` and the documentation to `/usr/share/doc`; no build system
runs.

## Tests

Not run yet. Upstream has a CMake suite in `test/`, built with
`GLM_BUILD_TESTS=ON`; the book installs the headers without it.
