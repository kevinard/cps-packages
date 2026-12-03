# library/abseil-cpp

- Upstream: https://abseil.io/ (repository: https://github.com/abseil/abseil-cpp)
- Releases: https://github.com/abseil/abseil-cpp/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/abseil-cpp.html#abseil-cpp

## Build

Shared libraries (`BUILD_SHARED_LIBS=ON`) with `ABSL_PROPAGATE_CXX_STD`,
as the book does.

## Tests

Not run yet. Upstream has a suite (`ABSL_BUILD_TESTING=ON`), which
needs GoogleTest; this tree does not package it, and the book does not
enable it either.
