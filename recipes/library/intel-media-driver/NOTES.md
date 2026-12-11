# library/intel-media-driver

- Upstream: https://github.com/intel/media-driver
- Releases: https://github.com/intel/media-driver/releases
- Source: GitHub's archive of the `intel-media-26.3.5` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/intel-media-driver

## Build

Configured as Arch does: `INSTALL_DRIVER_SYSCONF=OFF` keeps the
`/etc/profile.d` script that sets `LIBVA_DRIVER_NAME` out (libva picks
iHD for these GPUs on its own), and `MEDIA_BUILD_FATAL_WARNINGS=OFF`
lets newer compilers through. Upstream's default `ENABLE_NONFREE_KERNELS`
is kept, as in Arch: the prebuilt EU kernels ship in the source and are
needed for encoding and most video processing. The package holds the
driver (`usr/lib/dri/iHD_drv_video.so`, where `library/mesa` puts its VA
drivers too) and `libigfxcmrt`, the C for Media runtime, with its
headers.

## Tests

None run. The unit tests (`media_driver/linux/ult`) are built only with
`CMAKE_BUILD_TYPE=ReleaseInternal`, an internal build flavour, and Arch
does not run them either.
