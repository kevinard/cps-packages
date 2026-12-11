# apps/xdg-terminal-exec

- Upstream: https://github.com/Vladimir-csp/xdg-terminal-exec
- Releases: https://github.com/Vladimir-csp/xdg-terminal-exec/tags
- Source: GitHub tag archive.
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/xdg-terminal-exec

## Build

A POSIX shell script; `make` renders its manual page with scdoc. The
default preference list goes to `/usr/share/xdg-terminal-exec/`.

## Tests

Not run: the suite (`make test`) needs bats, which is not in the tree.
