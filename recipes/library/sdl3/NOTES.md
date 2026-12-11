# library/sdl3

- Upstream: https://www.libsdl.org/ (repository: https://github.com/libsdl-org/SDL)
- Releases: https://github.com/libsdl-org/SDL/releases
- Source: the `release-3.4.22` GitHub release asset.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/sdl3

## Build

Configured as Arch does (shared only, no RPATH). SDL loads most back ends
with `dlopen` at run time (`SDL_DEPS_SHARED`), so the toolchain only
provides their headers, and the package does not require them: a back
end whose library is missing at run time is skipped. The recipe publishes
`library/sdl3` and `apps/sdl3` (`testcontroller`, the gamepad tester Arch
also installs).

Built in: X11 (with Xcursor, XInput, XFixes, XRandR, XScrnSaver, XTest),
Wayland, KMSDRM, OpenGL/EGL/GLES and Vulkan, ALSA, D-Bus, udev, HIDAPI
with libusb, fribidi.

Off until their libraries are published, then to enable by deleting the
`-DSDL_...=OFF` and adding the package to the toolchain:

- PipeWire (`-DSDL_PIPEWIRE=OFF`, audio group): the laptop's sound server.
- PulseAudio (`-DSDL_PULSEAUDIO=OFF`, audio group's libpulse).
- JACK (`-DSDL_JACK=OFF`, pipewire-jack from the audio group).
- libdecor (`-DSDL_WAYLAND_LIBDECOR=OFF`, gtk group): window decorations
  on compositors without server-side ones (niri has them, so it is minor).
- IBus (`-DSDL_IBUS=OFF`) and liburing (`-DSDL_LIBURING=OFF`, sys group).

Not in anyone's list, so off for good: sndio (skipped by the media
group), libthai.

## Tests

`ctest` runs upstream's non-interactive tests (`testautomation`,
`testthread`, `testtimer` and the rest) with the dummy audio and video
drivers, which SDL's test CMake sets.
`main_testInitQuitSubSystem` exercises joystick and gamepad initialization.
The haptic case needs a udev event socket and is omitted in the sandbox.
