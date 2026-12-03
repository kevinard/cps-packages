# devel/git

- Upstream: https://git-scm.com/
- Releases: https://www.kernel.org/pub/software/scm/git/
- Sources: kernel.org's git directory, for the source and for the
  prebuilt `git-manpages` and `git-htmldocs` tarballs.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/git.html#git

Version 2.56.1 is the fixed release of BLFS security advisory
SA 13.1-116 (script comment).

## Build

`NO_RUST=1` builds without Git's optional Rust code, and `NO_TCLTK`
leaves out `gitk` and `git-gui`; the tree has no Tk. The reasons are not
otherwise recorded.

As the book does, the Perl modules go to the versioned `site_perl`
(`perllibdir`), and the man pages and HTML documentation come from the
prebuilt tarballs rather than asciidoc, rearranged into `html` and `text`
directories.

## Tests

`t0302-credential-store.sh` runs first on its own, then `make test -k`.
Both run with a private `HOME`. `GIT_UNZIP=nonexist` makes the tests that
need `unzip` skip; the tree has no `unzip`.

## Workarounds

The `git daemon` tests serve on loopback, so the recipe allows
`socket:inet` and `socket:inet6`.
