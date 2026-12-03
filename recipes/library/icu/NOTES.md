# library/icu

- Upstream: https://icu.unicode.org/ (repository: https://github.com/unicode-org/icu)
- Releases: https://github.com/unicode-org/icu/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/icu.html#icu

ICU 79 changed the library soname, so its users need a rebuild
(`docs/blfs-migration.md`).

## Patches

- `0001-icu4c-79-1-upstream-fix-1.patch`: BLFS's patch from the
  development book (r13.1-712), recommended for Thunderbird with system
  ICU. It is upstream pull request 4359 (committed): `VTimeZone::write()`
  emits the zone ID line with the `X-TZINFO:` prefix, so the output is
  valid iCalendar. The patch is rooted at `icu4c/`, one level above the
  tarball's `icu/`, so it is applied with `-p2`.

## Build

The recipe publishes `library/icu` (the libraries, headers and data) and
`devel/icu` (the tools, `icu-config` and their man pages).

## Tests

`make check` runs the upstream suite.

## License

`LICENSE`: Unicode-3.0 for ICU, the old ICU license for code from ICU
57.1 and earlier, the BSD-3-Clause and NAIST-2003 dictionary data, the
MIT nlohmann/json code in `libicutu`, and the HPND-sell-variant notice
of the installed `install-sh`. The Time Zone Database data is public
domain and is not named. `devel/icu`'s tools are Unicode-3.0.
Upstream installs the full `LICENSE` as `usr/share/icu/79.1/LICENSE`;
the script also installs it as `usr/share/licenses/icu/LICENSE`, which
`library/icu` collects.
