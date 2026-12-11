# library/libbluray

- Upstream: https://www.videolan.org/developers/libbluray.html (repository: https://code.videolan.org/videolan/libbluray)
- Releases: https://code.videolan.org/videolan/libbluray/-/tags and
  https://download.videolan.org/pub/videolan/libbluray/
- Source: VideoLAN GitLab's archives of the `1.5.1` tag and of the
  libudfread commit its `contrib/libudfread` submodule points at.
  1.5.1 has no tarball on download.videolan.org (the newest there is
  1.5.0); Arch builds the same tag from git.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libbluray

## Build

Meson, as Arch does, with fontconfig, FreeType and libxml2 required and
without BD-J (`-Dbdj_jar=disabled`): the BD-J menus need a JDK and Ant,
which the tree does not have. libudfread is not in the tree, so the
submodule is built in statically (`embed_udfread`, the default); its
license is installed as `libudfread-COPYING`. The recipe publishes
`library/libbluray` and `apps/libbluray-tools` (the `bd_*` tools).

## Tests

Upstream has no test suite.
