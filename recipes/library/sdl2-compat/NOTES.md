# library/sdl2-compat

- Upstream: https://github.com/libsdl-org/sdl2-compat
- Releases: https://github.com/libsdl-org/sdl2-compat/releases
- Source: the `release-2.32.74` GitHub release asset.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/sdl2-compat

## Build

Upstream defaults, as Arch does. It provides `libSDL2-2.0.so.0` and the
SDL 2 headers, `sdl2-config` and `SDL2main`/`SDL2_test` static helper
libraries (in the `devel` facet), and `sdl2.pc` as a link to
`sdl2-compat.pc` as in Arch. The tree has no classic SDL 2, so nothing
conflicts. libSDL2 opens libSDL3 with `dlopen`, so the package requires
`library/sdl3` by hand.

## Tests

`ctest` runs the non-interactive test programs with the dummy audio and
video drivers, against the toolchain's SDL 3. The subsystem test skips
the haptics check because the sandbox has no haptic input device.
