# library/cracklib

- Upstream: https://github.com/cracklib/cracklib
- Releases: https://github.com/cracklib/cracklib/releases
- Sources: the project's GitHub release assets, the source and the
  `cracklib-words` word list.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/cracklib.html#cracklib

## Build

The recipe publishes `library/cracklib` (the library, Python bindings,
headers and word lists) and `system/cracklib` (the tools).

The word list is installed as `/usr/share/dict/cracklib-words`, with
`words` linking to it. The book's step that adds the host name to an
extra word list is per-machine provisioning, so the package ships an
empty `cracklib-extra-words` collected with `preserve=#true` for the
administrator to fill.

The packed dictionary is not built during the build. `system/cracklib`'s
`cracklib-dictionary` trigger runs `create-cracklib-dict` on both word
lists and writes `/usr/lib/cracklib/pw_dict.*` on the installed system.
canopa-linux wrote it into the build root instead (commit f640c89).

## Tests

`make test` and upstream's Python suite (`cracklib.test()`) run. The
default dictionary does not exist at build time, so the script builds
one in `/build/dict` from the staged word list and tools and points the
Python suite at it. The suite needs a passwd entry for the build user,
which `build/sandbox` provides.
