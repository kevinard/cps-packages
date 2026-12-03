# library/libgudev

- Upstream: https://gitlab.gnome.org/GNOME/libgudev
- Releases: https://download.gnome.org/sources/libgudev/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libgudev.html

## Tests

None run. libgudev's tests need umockdev, which Meson treats as
optional, so without it the tests are not built and `ninja test` runs
nothing. `library/umockdev` builds against libgudev, so requesting it
here would make a cycle; a `bootstrap=#true` request would break it.
