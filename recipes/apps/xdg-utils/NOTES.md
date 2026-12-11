# apps/xdg-utils

- Upstream: https://gitlab.freedesktop.org/xdg/xdg-utils
- Releases: https://gitlab.freedesktop.org/xdg/xdg-utils/-/tags
- Source: GitLab tag archive for `v1.2.1` (1.2.1 has no release tarball on
  portland.freedesktop.org).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/xsoft/xdg-utils.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/xdg-utils

## Build

The tag archive holds only the DocBook sources of the manual pages and the
`.in` templates; the scripts embed the rendered text of their manual page.
Upstream renders that with xmlto and lynx, which are not in the tree, so
the recipe renders each page with xsltproc and the DocBook manpages
stylesheet, then a text copy with `groff -Tascii`, with section titles
rewritten the way lynx prints them. Only the scripts, man pages and
`LICENSE` are installed; the HTML pages are not built.

The empty `/usr/share/desktop-directories` is shipped, as Arch does, so
`xdg-desktop-menu install` works on a fresh system.

xdg-open falls back to `mimeopen` (`library/perl-file-mimeinfo`) on desktops
it does not recognize; that is optional, so it is not required.

## Tests

`make -j1 -C autotests test` runs the scripts against mocked desktop
tools. The test scripts share a fixture directory and must run serially.
The generic-mode tests check the implementation's registered-handler
priority and verify that a URL containing spaces never starts the browser.
