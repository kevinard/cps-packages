# build/autotools

- Upstream: none; a metapackage of this tree
- Releases: none; the version changes only with the recipe
- Source: none

Autoconf, Automake, Libtool and m4 on top of `build/base`, for recipes
that regenerate `configure`. The script runs `autoreconf -fi` on a
one-file Libtool library and builds it, to check that the set works
together.
