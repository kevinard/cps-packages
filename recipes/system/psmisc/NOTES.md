# system/psmisc

- Upstream: https://gitlab.com/psmisc/psmisc
- Releases: https://sourceforge.net/projects/psmisc/files/psmisc/
- Source: the SourceForge project's files, through
  `downloads.sourceforge.net`'s direct file path.
- Book: LFS 13.1-systemd, section 8.35 (Psmisc)

## Patches

- `0001-fuser-local-socket-device.patch`: `fuser` opens a socket only to
  learn the sockfs device number, which Internet and Unix sockets share.
  It used `AF_INET`; where a sandbox denies Internet-family sockets, every
  `fuser` call printed a spurious error and Unix-socket process lookup
  failed. The patch opens an `AF_UNIX` socket instead. This changes the
  program, not only the tests. Local, not submitted upstream.

## Tests

`make check` runs all of the upstream DejaGNU tests (77). The script
fails the build unless the summary reports at least one expected pass and
no `FAIL`, `ERROR`, `UNRESOLVED`, `XPASS` or unexpected results.
