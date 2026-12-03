# library/harfbuzz

- Upstream: https://harfbuzz.github.io/ (repository: https://github.com/harfbuzz/harfbuzz)
- Releases: https://github.com/harfbuzz/harfbuzz/releases
- Sources:
  - The project's GitHub release asset.
  - fontTools 4.68.0 from PyPI, for the tests only.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/harfbuzz.html#harfbuzz

## Build

Built with Graphite2 (`-D graphite2=enabled`, as the book does), ICU,
FreeType and GLib. The recipe publishes `library/harfbuzz` (the
libraries, headers, GIR and data) and `apps/harfbuzz` (`hb-view`,
`hb-shape` and the other tools).

HarfBuzz links ICU, so it needs a rebuild when ICU's soname changes, as
with ICU 79 (`docs/blfs-migration.md`). FreeType loads HarfBuzz at run
time and does not require it; images that need both install HarfBuzz
explicitly.

## Tests

`meson test` runs the upstream suite. The tests need fontTools, so the
script pip-installs it into `/build/fonttools-site` (`--target`) and puts
that on `PYTHONPATH`; it never reaches the package. canopa-linux used a
virtualenv under `/home/builder`, which is read-only here.
