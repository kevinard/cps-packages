# system/shared-mime-info

- Upstream: https://gitlab.freedesktop.org/xdg/shared-mime-info
- Releases: https://gitlab.freedesktop.org/xdg/shared-mime-info/-/tags
- Source: the GitLab tag archive, plus the `xdgmime` test helper at a pinned commit, unpacked into `subprojects/xdgmime` instead of the unpinned `wrap-git` master that upstream fetches
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/shared-mime-info.html

## Build

`-Dupdate-mimedb=false` because upstream requires it for `DESTDIR` installs. The script does not run `update-mime-database` either: it would write into the read-only root, and the package's `mime-database` trigger builds the database on the installed system.

## Tests

`ninja test` runs.

## Workarounds

`XML_CATALOG_FILES` points at `/usr/share/xml/catalog.d/*.xml` and `/etc/xml/catalog`, because build toolchains do not run `devel/docbook-xml`'s catalog trigger.
