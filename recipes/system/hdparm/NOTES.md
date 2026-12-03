# system/hdparm

- Upstream: https://sourceforge.net/projects/hdparm/
- Releases: https://sourceforge.net/projects/hdparm/files/hdparm/
- Source: the SourceForge project's files, through
  `downloads.sourceforge.net`'s direct file path. The short URL form
  failed with CPS before its Referer fix (5e0521f) and works with it.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/hdparm.html#hdparm

## Build

There is no `configure`; `make install` takes `binprefix=/usr`, as the
book does.

## Tests

None: the book lists no upstream suite. canopa-linux checked the
installed tool by hand; those checks are not part of this recipe.
