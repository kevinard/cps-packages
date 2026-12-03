# system/dosfstools

- Upstream: https://github.com/dosfstools/dosfstools
- Releases: https://github.com/dosfstools/dosfstools/releases
- Source: the `dosfstools-4.2.tar.gz` asset of the GitHub release.
- Book: BLFS 13.1-systemd, chapter 5 (dosfstools). The header names no
  page.

## Build

`--enable-compat-symlinks` installs the old tool names (`mkdosfs`,
`dosfsck` and the others) as links to the current ones.

## Tests

`make check` runs the upstream suite.
