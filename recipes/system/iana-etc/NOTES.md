# system/iana-etc

- Upstream: https://github.com/Mic92/iana-etc
- Releases: https://github.com/Mic92/iana-etc/releases
- Source: the `iana-etc-20261106.tar.gz` asset of the GitHub release.
- Book: LFS 13.1-systemd, section 8.4 (Iana-Etc). The version follows the
  LFS development book (r13.1-42-systemd); see `docs/lfs-migration.md`.

The package installs `/etc/services` and `/etc/protocols`. Other recipes'
test suites request it when they need `/etc/services`.

## Tests

No upstream suite. The script checks that both files are non-empty and
contain the `ssh 22/tcp` and `tcp 6` entries.

## License

CC0-1.0: `services` and `protocols` are generated from IANA's protocol
registries, which IANA dedicates under CC0 1.0
(https://www.iana.org/help/licensing-terms). The release ships no
license file.
