# library/libpulse

- Upstream: https://gitlab.freedesktop.org/pulseaudio/pulseaudio
- Releases: https://www.freedesktop.org/software/pulseaudio/releases/
- Source: freedesktop.org's release directory. Arch builds a git snapshot
  of master (17.0+r134); this recipe uses the 17.0 release, since only
  the client half is built and Arch's extra patch is for the daemon's
  ALSA UCM code.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/pulseaudio
  (`libpulse`)

## Build

Client only (`-Ddaemon=false`): PipeWire's `pipewire-pulse` is the sound
server. `library/libpulse` holds everything, as Arch's `libpulse`: the
libraries, `pactl`, `pacat` and its `paplay`/`parec`/`pamon`/`parecord`
links, the shell completions, and the headers, pkg-config, CMake and Vala
files. The tools link the private `libpulsecommon` under
`/usr/lib/pulseaudio`, and a library outside the standard directories
provides no soname, so they ship in its package (see `library/vala`).
17.0-1 published them as `apps/libpulse-tools`, which could not install.

Disabled: man pages (they need `xmltoman`, not in the tree), Doxygen,
`libasyncns` (not in the tree; libpulse resolves names synchronously
instead) and GTK. X11 support (`x11-xcb`, for the X11 credential
properties) and GLib's mainloop are enabled as in Arch.

`/etc/pulse/client.conf` is not packaged: it only restates the built-in
defaults as comments, and libpulse runs without it. Arch uses it to set
`autospawn = no`; with no daemon installed, autospawn has nothing to
start.

## Tests

`meson test` runs the client tests (the daemon tests are not built).
