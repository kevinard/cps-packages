# library/lilv

- Upstream: https://gitlab.com/lv2/lilv
- Releases: https://download.drobilla.net/
- Source: the author's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/lilv

## Build

The recipe publishes `library/lilv` (which requires `library/lv2` for the
specification bundles it loads) and `apps/lilv` (the tools, their man
pages and bash completion). The completion file is moved from
`/etc/bash_completion.d` to `/usr/share/bash-completion/completions`.

Disabled: the reference documentation (Doxygen, Sphinx) and the Python
bindings (Arch's `python-lilv`; nothing in the tree uses them and their
tests need NumPy).

## Tests

`meson test` runs the whole suite.
