# library/pipewire

- Upstream: https://gitlab.freedesktop.org/pipewire/pipewire
- Releases: https://gitlab.freedesktop.org/pipewire/pipewire/-/tags
- Source: GitLab's archive of the release tag (upstream publishes no
  tarballs).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/pipewire.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/pipewire

## Build

Configured like Arch, minus the parts whose dependencies are not in the
tree. Enabled explicitly: ALSA, Bluetooth (bluez5 with SBC, AAC through
fdk-aac, aptX through libfreeaptx, LDAC encoding, Opus, LC3, G.722),
libcamera, V4L2, the GStreamer plugin and device provider, WebRTC echo
cancellation (webrtc-audio-processing 1.x), LV2 (lilv), libmysofa,
EBU R128, FFTW, libsndfile, libpulse (pulse-tunnel), Avahi (zeroconf,
RAOP and snapcast discovery), RAOP with OpenSSL, libusb, readline
(`pw-cli`), GSettings, and the PulseAudio, JACK, ALSA and V4L2
replacements. `session-managers=[]`: WirePlumber is its own recipe
(`system/wireplumber`).

Disabled: docs and man pages (both need Doxygen, which the tree does not
have), the system-wide service (Arch's `pipewire-system-services`, "not
recommended"; it would add a `pipewire` account), FFmpeg and JACK SPA
plugins, LDAC decoding and LC3plus (as Arch), Vulkan, SDL 2 examples,
ROC, FFADO, ONNX Runtime, the X11 bell (libcanberra), the ModemManager
HFP backend, spandsp PLC, SELinux, snap, examples, and the PAM limits
file (`rlimits-install=false`, as Arch).

Packages:

- `library/pipewire`: `libpipewire`, headers, modules, SPA plugins, the
  ALSA card profiles and their udev rule, translations.
- `system/pipewire`: the daemons (`pipewire`, `pipewire-pulse`,
  `pipewire-avb`, `pipewire-aes67`), `pw-*` and `spa-*` tools,
  configuration under `/usr/share/pipewire`, systemd user units and the
  PulseAudio GSettings schema.
- `library/pipewire-alsa`: the ALSA PCM and control plugins and their
  configuration. alsa-lib reads `/usr/etc/alsa/conf.d` (as well as
  `/etc/alsa/conf.d`), so the package ships links there instead of in
  `/etc` (Arch links from `/etc/alsa/conf.d`); `99-pipewire-default.conf`
  makes PipeWire the default ALSA device.
- `library/pipewire-jack`: the `libjack*` replacements in `/usr/lib`
  (`libjack-path=/usr/lib`, as Arch), JACK headers and pkg-config files.
  It requires `system/pipewire` for `jack.conf` and a running server.
- `library/pipewire-libcamera`: the libcamera SPA plugin.
- `library/gst-plugin-pipewire`: the GStreamer plugin.

The packages do not require `system/wireplumber` (Arch's
`pipewire-session-manager`) or `system/rtkit`; an image that wants sound
installs both.

## Tests

`meson test` runs the whole suite with `XDG_RUNTIME_DIR` pointing at a
private directory.
