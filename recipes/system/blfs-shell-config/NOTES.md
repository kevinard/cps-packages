# system/blfs-shell-config

- Upstream: https://www.linuxfromscratch.org/blfs/ and
  https://www.linuxfromscratch.org/lfs/
- Releases: https://www.linuxfromscratch.org/blfs/downloads/ and
  https://www.linuxfromscratch.org/lfs/downloads/
- Source: the BLFS 13.1-systemd HTML book tarball and the single-page LFS
  13.1 book, from linuxfromscratch.org's versioned `13.1-systemd/`
  download directories.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/profile.html
  and https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/skel.html

The package holds the shell startup files the books write by hand:
`/etc/profile`, `/etc/bashrc`, `/etc/profile.d/*.sh`, the `/etc/skel`
dot files, LFS's `/etc/inputrc`, `/etc/locale.conf`, `/etc/issue` and
`/etc/dircolors`. All of `/etc` is collected with `preserve=#true`.

## Build

The script does not retype the books' files. A Python extractor parses
the HTML pages and writes the content of each `cat > FILE << "EOF"` block
from BLFS's profile page and LFS's `/etc/inputrc` block, and asserts that
it found exactly the expected set of files. `~/` targets go to
`/etc/skel` with mode 0600, as the book advises. `/etc/locale.conf`
(`LANG=en_US.UTF-8`) and the Canopa `/etc/issue` are written directly,
`dircolors -p` writes `/etc/dircolors`, and the MIT notices of both books
become the license files. The extractor also has a branch for
`devel/xorg-build-config`, which canopa-linux generated the same way.

The toolchain requests `devel/xorg-build-config` with `bootstrap=#true`.
canopa-linux built it later than this package, so the BLFS import turned
the build dependency into a bootstrap request (`docs/blfs-migration.md`).
Revision 13.1-2 rebuilt the package once `devel/xorg-build-config` was
first published.

## Tests

None upstream. `bash -n` checks the syntax of every generated shell file.
