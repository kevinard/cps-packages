# system/net-tools

- Upstream: https://net-tools.sourceforge.io/
- Releases: https://sourceforge.net/projects/net-tools/files/
- Source: the SourceForge project's files, through
  `downloads.sourceforge.net`'s direct file path.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/net-tools.html#net-tools

## Build

As the book does, `make config` runs non-interactively with the defaults,
a `sed` turns off ROM, X.25 and ROSE support, and the script removes the
commands other packages own: `hostname`, `dnsdomainname`, `domainname`,
`nisdomainname`, `ypdomainname` and `ifconfig` (with its manual page),
and all section 1 manual pages. It installs into a private directory
first and copies the result into `$DESTDIR`.

A plain `make` runs before `make install`, because the install target
does not wait for the programs it installs and races under parallel
make.

## Tests

None: the book states there is no upstream suite. canopa-linux checked
the installed tools by hand; those checks are not part of this recipe.
