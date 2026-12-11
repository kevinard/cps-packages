# library/freeglut

- Upstream: https://freeglut.sourceforge.net/ (repository: https://github.com/FreeGLUTProject/freeglut)
- Releases: https://github.com/FreeGLUTProject/freeglut/releases
- Source: the `v3.8.0` GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/x/freeglut.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/freeglut

## Build

Configured as Arch does: the X11 back end (upstream's default; the
Wayland one replaces X11 rather than adding to it), shared library only,
`FREEGLUT_REPLACE_GLUT` (`libglut.so`, `glut.pc`). `freeglut.pc` is a
link to `glut.pc`, as in Arch. The demos are built but not installed.
The package requires `library/glu` because its headers include
`GL/glu.h`.

## Tests

Upstream registers no tests; the demos are interactive programs.
