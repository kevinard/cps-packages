# devel/patchutils

- Upstream: https://github.com/twaugh/patchutils
- Releases: https://github.com/twaugh/patchutils/releases
- Source: the project's GitHub release asset.

The kernel's `scripts/livepatch/klp-build`, which `cps kernel livepatch build`
runs, needs `recountdiff`; `system/kernel-unsigned`'s toolchain requests this
package so `cps develop system/kernel-unsigned` can build livepatches.

## Build

Upstream's defaults with PCRE2 regular expressions (`--with-pcre2`). The
scripts need Perl (`recountdiff`, `splitdiff`, `fixcvsdiff`, `unwrapdiff`),
Bash and, for `patchview-wrapper`, Python.

## Tests

`make check` runs upstream's whole suite; the six expected failures are
upstream's `XFAIL_TESTS`.
