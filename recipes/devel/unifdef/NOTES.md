# devel/unifdef

- Upstream: https://dotat.at/prog/unifdef/
- Releases: https://dotat.at/prog/unifdef/
- Source: the author's site.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/unifdef.html#unifdef

## Build

A `sed` renames the identifier `constexpr` in `unifdef.c`, a keyword in
C23, which GCC uses by default. Another makes the Makefile's `ln -s`
into `ln -sf`; the reason is not recorded.

## Tests

`make test` runs the upstream suite with `LC_ALL=C`.
