# library/libedit

- Upstream: https://thrysoee.dk/editline/ (the portable release of NetBSD's libedit)
- Releases: https://thrysoee.dk/editline/
- Source: the tarball on the upstream page.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libedit

## Build

Plain `./configure --prefix=/usr --disable-static`. The headers
(`histedit.h`, `editline/readline.h`) and man pages do not collide with
`library/readline`. The version replaces the `-` of upstream's
`DATE-3.1` with a `.`, since CPS reserves `-` for the revision.

## Tests

The distribution has no test suite.
