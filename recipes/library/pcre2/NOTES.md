# library/pcre2

- Upstream: https://www.pcre.org/ and https://github.com/PCRE2Project/pcre2
- Releases: https://github.com/PCRE2Project/pcre2/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/pcre2.html

The recipe takes PCRE2 10.49, newer than the book's, after canopa-linux's
LFS advisory audit (docs/lfs-migration.md).

## Build

- PCRE2 is in the compiler loop (Grep links it), so it requests
  `build/base` with `bootstrap=#true`; see docs/bootstrap.md.
- The book's options: Unicode, JIT, the 16- and 32-bit libraries,
  compressed-file support in `pcre2grep` and readline in `pcre2test`.
- Two packages: `library/pcre2` (libraries, headers, `.pc` files,
  manual pages, documentation) and `devel/pcre2-tools` (`pcre2grep`,
  `pcre2test`, `pcre2-config`).

## Tests

`make check` runs upstream's suite.
