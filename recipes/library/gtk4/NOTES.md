# library/gtk4

- Upstream: https://gitlab.gnome.org/GNOME/gtk
- Releases: https://download.gnome.org/sources/gtk/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gtk4

## Build

Wayland, X11 and Broadway backends, Vulkan (glslc compiles the shaders),
introspection, man pages (docutils), cloud providers in the file chooser,
as Arch. Off until their libraries are in the tree, each needing a
revision bump to enable:

- `-D media-gstreamer=disabled`: GStreamer (audio group). Without it
  `GtkVideo` and `GtkMediaFile` play nothing.
- `-D print-cups=disabled`: CUPS (print group); only the file backend.
- `-D colord=disabled`, `-D tracker=disabled`, `-D sysprof=disabled`.

The gi-docgen reference, the examples and the interactive test programs
(`-D build-tests=false`) are off; the test suite is built.

Packages:

- `library/gtk4`: library, GIR, settings schemas, MIME types, translations, the
  print backend module, and `settings.ini` (Adwaita theme and icons,
  Adwaita Sans font, as Arch). It requires the data GTK reads at run time:
  the Adwaita icon theme and fonts, hicolor, shared-mime-info, librsvg.
  Images should also install `library/dconf`, the GSettings backend.
- `apps/gtk4`: `gtk4-builder-tool`, `gtk4-launch`, `gtk4-broadwayd` and
  the other tools, with man pages.
- `apps/gtk4-demos`: `gtk4-demo`, `gtk4-widget-factory`,
  `gtk4-node-editor`, `gtk4-print-editor` and their data, Arch's
  `gtk4-demos`.
- `apps/gtk-update-icon-cache`: `gtk4-update-icon-cache`, the
  `gtk-update-icon-cache` link GTK 3 and older tools call, and the
  `icon-caches` trigger. Its handler, `gtk-update-icon-caches` (installed
  in `usr/libexec/canopa`), rebuilds `icon-theme.cache` for every theme
  under `/usr/share/icons` with an `index.theme`, and removes the cache of
  a directory that is no longer a theme. It deletes the old cache before
  writing, so the trigger writes its output in full.

GTK 4 loads its print backend modules by scanning their directory, so no
GIO module cache trigger is needed (Arch's `gtk4-querymodules` hook only
speeds that up).

## Tests

`meson test` runs with upstream's `broadway` test setup, as upstream CI
does in `.gitlab-ci/run-tests.sh`: the script starts the freshly built
`gtk4-broadwayd :5` with a private runtime directory and runs the suite in
`dbus-run-session`. broadwayd opens a loopback HTTP port, so the sandbox
allows inet sockets. Toolchains run no triggers, so the script builds
private GdkPixbuf loader and MIME caches (`GDK_PIXBUF_MODULE_FILE`,
`XDG_DATA_DIRS`); without them every SVG icon fails to load.

Left out:

- the suites CI leaves out: `failing`, `broadway_failing`, `flaky`,
  `headless`, `gsk-compare-broadway`;
- `gsk-gl` and `gsk-vulkan`: the renderer comparison tests need a GPU
  render node, and the sandbox has no `/dev/dri`;
- `needs-udmabuf`, and the Cairo `dmabuf-mipmap` comparisons (listed in
  `gtk4-skipped-tests`), which open `/dev/udmabuf`;
- the SVG renderer tests `text-decorations-galore.svg` and
  `text-text-03-b.svg` (`gtk4-skipped-tests`): their reference images were
  rendered with fonts the toolchain does not have;

`gtk4-skipped-tests` holds exact names for `meson test --exclude`.
The gesture fixture waits for the mapped window to draw before injecting
pointer events. Broadway can resize its surface before allocating child
widgets, which caused the events to hit the top-level window.
The moved-widget double-click test uses a longer interval to allow the
intervening frame to finish on a busy build worker.
The suite uses `C.UTF-8` so the clipboard tests see the UTF-8 MIME types
they expect.
`--timeout-multiplier 4` gives the slow tests (`sortlistmodel-exhaustive`,
`pattern-billion-laughs`) room on 4 build jobs.
