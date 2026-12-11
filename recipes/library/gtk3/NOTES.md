# library/gtk3

- Upstream: https://gitlab.gnome.org/GNOME/gtk (gtk-3-24 branch)
- Releases: https://download.gnome.org/sources/gtk/3.24/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gtk3

## Build

Wayland, X11 and Broadway backends, introspection, man pages (xsltproc
and the DocBook stylesheets), cloud providers in the file chooser, as Arch.
Off until their libraries are in the tree: colord (`-D colord=no`), CUPS
(`-D print_backends=file,lpr`, so the file and lpr backends only), Tracker 3
search (`-D tracker3=false`, Arch carries a patch for the legacy Tracker
option, not needed here). Each needs a revision bump to enable. The
gtk-doc reference and the examples are off.

Packages:

- `library/gtk3`: libraries, GIR, settings schemas, translations, the
  input method modules, `settings.ini` (Adwaita theme and icons, Adwaita
  Sans font, as Arch), and `gtk-query-immodules-3.0` with the `immodules`
  trigger. GTK 3 loads its input method modules (Wayland `text-input`,
  XIM, ...) only through `immodules.cache`, so the tool and trigger live
  with the library rather than in `apps/gtk3`.
  The library package also ships the keyboard bindings and multipress
  configuration. Its development files include the Autoconf macros.
- `apps/gtk3`: `gtk-builder-tool`, `gtk-launch`, `gtk-query-settings`,
  `gtk-encode-symbolic-svg`, `broadwayd`, and their man pages.
- `apps/gtk3-demos`: `gtk3-demo`, `gtk3-widget-factory`,
  `gtk3-icon-browser` and their data.

GTK 3 also builds `gtk-update-icon-cache`; the script deletes it, since
`apps/gtk-update-icon-cache` comes from GTK 4's build (as in Arch), and
the library requires that package for the icon cache trigger.

The library requires the runtime data GTK reads: the Adwaita icon theme
and fonts, hicolor, shared-mime-info, and librsvg for SVG icons. Images
should also install `library/dconf` (the GSettings backend), which Arch
lists as a dependency.

## Tests

`meson test` runs the default setup (upstream excludes the `flaky` and
`failing` suites) on Xvfb with a private D-Bus session. The script builds
the GdkPixbuf loader, MIME and GSettings caches in the build directory.
The accessibility bus needs the compiled desktop schemas to start, and
the icon reftests use Adwaita. The suite skips `/a11y/tree/focus`, which
needs a window manager to assign focus. The timeout multiplier allows
the default-value tests to finish on a busy worker.
