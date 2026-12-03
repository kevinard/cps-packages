# devel/linux-headers

- Upstream: https://www.kernel.org/
- Releases: https://cdn.kernel.org/pub/linux/kernel/v6.x/
- Source: kernel.org's CDN.

## Build

The UAPI headers follow the tree's maintained 6.12 long-term kernel
series, not the newer kernel LFS uses (`docs/lfs-migration.md`). As LFS
does, `make headers` generates them and the script deletes everything
under `usr/include` that is not a `.h` file.

The headers are needed to build Glibc and the compiler, so the recipe
requests `build/base` and `devel/perl` with `bootstrap=#true`, like the
compiler loop (`docs/bootstrap.md`).
