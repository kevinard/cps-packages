# library/log4cplus

- Upstream: https://log4cplus.github.io/log4cplus/ and
  https://github.com/log4cplus/log4cplus
- Releases: https://github.com/log4cplus/log4cplus/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/log4cplus.html#log4cplus

## Tests

`make check` runs upstream's suite.

## License

`LICENSE`: each file is under either the two-clause BSD license or
Apache 2.0, so both apply. The bundled thread pool (`threadpool/`,
used by `src/global-init.cxx`) is under the zlib license
(`threadpool/COPYING`). Upstream's install puts neither in place, so
the script installs `LICENSE` and `threadpool/COPYING` (as
`threadpool-COPYING`) under `usr/share/licenses/log4cplus/`.
