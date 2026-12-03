# library/gmmlib

- Upstream: https://github.com/intel/gmmlib
- Releases: https://github.com/intel/gmmlib/tags
- Source: GitHub's archive of the `intel-gmmlib-22.10.2` tag. The book
  uses `lfs-book/gmmlib`, a fork that re-tags releases with shorter
  names; its archive unpacks to the same files.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/gmmlib.html#gmmlib

## Build

`-W no-author` silences CMake's developer warnings. The manifest declares
four header directories explicitly because they would otherwise be empty
or missed by `collect`.

## Tests

The default `ninja` target builds and runs the upstream ULT tests, so
there is no separate test step.
