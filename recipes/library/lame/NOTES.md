# library/lame

- Upstream: https://lame.sourceforge.io/
- Releases: https://sourceforge.net/projects/lame/files/lame/
- Source: SourceForge's download host.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/lame.html

## Build

As the book does, the script clears `hardcode_libdir_flag_spec` in
`configure` so the tools carry no RPATH, and builds `mp3rtp`
(`--enable-mp3rtp`). It then makes every installed directory mode 755;
the reason is not recorded.

The recipe publishes `library/lame` (the library, headers and HTML
documentation) and `apps/lame` (`lame`, `mp3rtp` and the man page).

## Tests

`make test` runs against the uninstalled library through
`LD_LIBRARY_PATH`. canopa-linux's Python guard that hashed the test inputs
before and after the run was removed, and with it the `devel/python`
request.
