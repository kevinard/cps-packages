# library/liburcu

- Upstream: https://liburcu.org/
- Releases: https://lttng.org/files/urcu/
- Source: LTTng's download directory. lttng.org once refused CPS's
  requests because they carried no `User-Agent`, and a BLFS mirror URL was
  added; it was removed once CPS sent one, so the recipe uses only the
  official URL.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/liburcu.html

Version 0.15.7 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 0.15.6.

## Tests

`make check` runs.
