# library/libpng

- Upstream: https://www.libpng.org/pub/png/libpng.html
- Releases: https://sourceforge.net/projects/libpng/files/libpng16/
- Source: SourceForge's download host, for libpng and for the APNG patch
  from the libpng-apng project
  (https://sourceforge.net/projects/libpng-apng/files/libpng16/).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libpng.html

## Patches

- `libpng-1.6.59-apng.patch.gz`: the libpng-apng project's patch, which
  adds animated PNG support. The book applies it; libpng upstream does
  not carry it. It is a pinned download, not a checked-in file, and the
  script applies it with plain `patch -p1`.

## Build

As the book does, the script installs `README` and `libpng-manual.txt`
as documentation. The recipe publishes `library/libpng` (the libraries,
headers, man pages and documentation) and `apps/libpng-tools`
(`libpng-config`, `pngfix` and `png-fix-itxt`).

## Tests

`make check` runs.
