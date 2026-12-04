# library/python-pillow

- Upstream: https://python-pillow.org/ (repository:
  https://github.com/python-pillow/Pillow)
- Releases: https://pypi.org/project/pillow/
- Source: PyPI

Written for this tree as a test dependency of `library/graphviz`, whose
regression tests compare rendered images with it; no book page.

## Patches

- `0001-build-without-pybind11.patch`: `setup.py` imports pybind11 only
  for its `ParallelCompile` helper. The tree does not package pybind11,
  so the patch drops it; setuptools still builds the extensions in
  parallel. Not upstream.

## Build

Pillow enables each image library it finds. The toolchain requests
zlib and libjpeg (required), libtiff, FreeType, Little CMS, libwebp and
libxcb. OpenJPEG (JPEG 2000), libimagequant, libraqm and libavif have no
recipe, so those features are off.

## Tests

`selftest.py` and the pytest suite in `Tests/` run against the built
wheel in a venv (5184 pass in 13.0.0). About 500 tests skip themselves:
those for the codecs that are off (raqm, AVIF, JPEG 2000,
libimagequant), those that need optional modules (NumPy, PyArrow,
psutil, olefile, Qt, Tk), external tools (Ghostscript, `djpeg`,
`wl-clipboard`), an X display, the extra test images upstream keeps in
a separate repository, or another OS.
