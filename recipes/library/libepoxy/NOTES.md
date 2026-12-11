# library/libepoxy

- Upstream: https://github.com/anholt/libepoxy
- Releases: https://download.gnome.org/sources/libepoxy/
- Source: GNOME's release server, where the book downloads it.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libepoxy.html

## Build

The script sources `/etc/profile.d/xorg.sh` from `devel/xorg-build-config`
and checks that `XORG_PREFIX` is `/usr`. `library/mesa` provides the GL
and EGL headers. The package requires `library/mesa` and `library/libx11`:
libepoxy loads libGL and libEGL with dlopen, so no generated ELF
requirement names them, yet `epoxy.pc` requires `egl`, `gl` and `x11`.

## Tests

`ninja test` runs. canopa-linux ran the suite under a private Xvfb; the
tree has no Xvfb, so the tests that need an X server skip.
