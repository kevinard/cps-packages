# system/tzdata

- Upstream: https://www.iana.org/time-zones
- Releases: https://data.iana.org/time-zones/releases/
- Source: IANA release directory
- Book: LFS 13.1-systemd, section 8.5.2.2 (Adding time zone data, part of Glibc's configuration). The version follows the LFS development book (r13.1-42-systemd); see `docs/lfs-migration.md`.

## Build

The zone files are compiled into `zoneinfo`, `zoneinfo/posix` and `zoneinfo/right` with America/New_York as the `posixrules` zone, as the book does, but with `zic -b fat`. That is the maintainer's decision: slim files, zic's default, leave out the transitions the POSIX TZ footer implies, and some readers, such as `python-dateutil`, ignore that footer.

## License

`LicenseRef-IANA-TZ-Public-Domain`: `LICENSE` puts the data in the
public domain, which has no SPDX identifier. `LICENSE` is installed.
