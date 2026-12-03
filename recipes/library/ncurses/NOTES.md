# library/ncurses

- Upstream: https://invisible-island.net/ncurses/
- Releases: https://invisible-mirror.net/archives/ncurses/
- Source: `invisible-mirror.net`, Thomas Dickey's own download site.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/ncurses.html

## Build

- ncurses is in the compiler loop (Bash and other loop members link it),
  so it requests `build/base` with `bootstrap=#true`; stage 1 builds
  against the seed's ncurses. See docs/bootstrap.md.
- The book's configuration and fixups: wide-character libraries only,
  versioned symbols, shared C++ binding, `.pc` files. `curses.h` is edited
  to always use the wide-character definitions, and `libncurses.so`,
  `libform.so`, `libpanel.so`, `libmenu.so`, `libcurses.so` and the
  matching `.pc` names link to the wide-character libraries, so programs
  that ask for the non-wide names get them.
- Two packages: `library/ncurses` (libraries, headers, terminfo database,
  manual pages, documentation) and `system/ncurses-tools` (`tic`,
  `infocmp`, `tput`, `clear` and the other programs).
- `system/ncurses-tools` requires `system/busybox` for `/bin/sh`, which
  its shell scripts use. `system/bash` would close a build cycle: Bash
  links ncurses.

## Tests

Upstream's test programs need a terminal and an installed ncurses. The
script instead compiles a small program against the staged headers and
library and checks that it loads the `xterm` entry from the staged
terminfo database and reads its `cup` capability.
