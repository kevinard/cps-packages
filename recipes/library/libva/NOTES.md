# library/libva

- Upstream: https://github.com/intel/libva
- Releases: https://github.com/intel/libva/tags
- Source: GitHub's archive of the `2.24.1` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libva.html

## Build

libva and Mesa depend on each other: Mesa builds against libva, and
libva's GLX support needs Mesa. canopa-linux built libva, then Mesa, then
rebuilt libva. Here `library/mesa` and `apps/mesa` are bootstrap requests
(docs/bootstrap.md, "Build cycles"), and Meson runs with
`-D with_glx=auto`: stage 1 builds libva without GLX, and once Mesa is
published the recipe is stale and is rebuilt with it. The `2.24.1-2`
revision is that rebuild. X11 and Wayland support are on.

Built Wayland/DRM-only (`-D with_glx=no -D with_x11=no -D with_wayland=yes`)
under Canopa's Wayland-only policy, dropping X11 client libraries and the
Mesa GLX bootstrap cycle. It makes every installed directory mode 755;
the reason is not recorded.

## Tests

None run: the book says the package has no test suite.
