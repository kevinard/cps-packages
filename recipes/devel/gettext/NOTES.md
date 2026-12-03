# devel/gettext

- Upstream: https://www.gnu.org/software/gettext/
- Releases: https://ftp.gnu.org/gnu/gettext/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.36 (`docs/lfs-packages.tsv`)

## Build

The recipe publishes `library/gettext` (`libintl`, `libasprintf`,
`libgettextpo`, headers and data under `/usr/share`) and `devel/gettext`
(the programs and `/usr/libexec` helpers). Recipes that install
translations request `devel/gettext`.

## Tests

`make check` runs the upstream suite.
