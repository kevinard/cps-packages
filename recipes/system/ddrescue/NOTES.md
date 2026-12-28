# system/ddrescue

- Upstream: https://www.gnu.org/software/ddrescue/ddrescue.html
- Releases: https://ftp.gnu.org/gnu/ddrescue/
- Source: ftp.gnu.org. Upstream publishes only `.tar.lz`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/ddrescue

The tarball's signature by Antonio Diaz Diaz
(`1D41C14B272A2219A739FA4F8FE99503132D7742`) was checked when the recipe was
written.

## Build

`xz` unpacks the source, as it reads the lzip format too and the tree has no
lzip. `configure` is not Autoconf's and takes the compiler flags only as
arguments.

## Tests

`make check` runs upstream's suite. Nothing is skipped.
