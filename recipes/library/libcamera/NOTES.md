# library/libcamera

- Upstream: https://gitlab.freedesktop.org/camera/libcamera (formerly
  git.libcamera.org)
- Releases: https://gitlab.freedesktop.org/camera/libcamera/-/tags
- Source: GitLab's archive of the release tag (upstream publishes no
  tarballs). The archive has no git metadata, so the script writes
  `.tarball-version`, as Arch does.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libcamera

## Build

Pipelines: `simple` (the XPS 9315's IPU6 sensor path, with the software
ISP and its GPU path through EGL/GLES), `uvcvideo` and `ipu3`, with the
`simple` and `ipu3` IPAs. Arch's `auto` also builds the `virtual`
pipeline, which needs libyuv; libyuv is not in the tree and Meson's
fallback would download it, so `virtual` is left out. Tests add the
`vimc` pipeline and IPA themselves.

Packages: `library/libcamera` (libraries, IPA modules and their proxy
workers, tuning files), `apps/libcamera-tools` (`cam`, `lc-compliance`,
`libcamerify` and `v4l2-compat.so`), `library/gst-plugin-libcamera`
(`libcamerasrc`), so the library does not pull GStreamer.

Disabled: `qcam` (Qt), the SDL output of `cam` (no SDL 2 yet), tracing
(LTTng), the Python bindings (pybind11 is not in the tree), the
documentation, the Android layer, and `libdw` (not in the tree).
`-Dwerror=false`: upstream defaults to `werror=true`, which turns new
compiler warnings into build failures.

IPA modules are not signed. libcamera signs them with a key generated
at build time by the `openssl` program, which the toolchain does not
include: a random key per build would make the build unreproducible, and
CPS strips the modules after the build, which would break the signatures
anyway (Arch strips and re-signs them by hand). Unsigned modules run
isolated in the `*_ipa_proxy` worker processes, which libcamera supports
on every pipeline; it costs an IPC round trip per frame.

`library/python-ply` is new for this recipe (the Mojo IPC generator
imports it).

## Tests

`meson test` excludes the camera, media device and V4L2 suites because
the sandbox has no media hardware or vimc device. The individual
sensor, delayed-control, fence and mapped-buffer tests initialize the
camera manager and need a sysfs media device. The individual control,
serialization and process tests listed in the recipe need media
enumeration or nested namespaces.
