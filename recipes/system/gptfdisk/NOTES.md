# system/gptfdisk

- Upstream: https://www.rodsbooks.com/gdisk/
- Releases: https://sourceforge.net/projects/gptfdisk/files/gptfdisk/
- Source: the SourceForge project's files, through
  `downloads.sourceforge.net`'s direct file path.
- Book: BLFS 13.1-systemd, chapter 5 (gptfdisk). The header names no
  page.

## Patches

- `0001-gptfdisk-1-0-10-convenience-1.patch`: BLFS's patch. It adds an
  `install` target to the Makefile for `gdisk`, `cgdisk`, `sgdisk` and
  `fixparts` and their manual pages. BLFS-specific, not upstream.
  canopa-linux applied it with fuzz; it was rebased onto the released
  source so it applies with `--fuzz=0` (`docs/blfs-migration.md`).

## Build

As the book does, a `sed` makes `gptcurses.cc` include the ncurses header
without the `ncursesw/` prefix, and another installs into `/usr/sbin`,
which the merged-`/usr` step folds into `/usr/bin`.

## Tests

`make test` runs the upstream tests.
