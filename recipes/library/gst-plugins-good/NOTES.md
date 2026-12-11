# library/gst-plugins-good

- Upstream: https://gitlab.freedesktop.org/gstreamer/gstreamer (subproject
  `gst-plugins-good`)
- Releases: https://gstreamer.freedesktop.org/src/gst-plugins-good/
- Source: GStreamer's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/gst10-plugins-good.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gstreamer
  (`gst-plugins-good`)

## Build

The GdkPixbuf plugin's pkg-config check needs the shared MIME database.

Features stay on `auto`; the external plugins Arch builds are enabled
explicitly so a missing dependency fails the configure step: aalib,
AMR (opencore-amr), bz2, cairo, DV (libdv), FLAC, gdk-pixbuf, JPEG, LAME,
mpg123, PNG, PulseAudio, shout2, Speex, TagLib, TwoLAME, VPX, WavPack,
ximagesrc, V4L2 (with libv4l2 and gudev), HLS decryption with Nettle,
ORC and the NASM deinterlacer code.

The soup HTTP plugin is built with `-Dsoup-lookup-dep=false`: it loads
libsoup 3 at run time, so it builds before `library/libsoup3` exists. It
works only on images that install libsoup3, and the package does not
require it.

Disabled: `dv1394` (libraw1394, libavc1394 and libiec61883 are not in
the tree), `gtk3` (Arch ships it as `gst-plugin-gtk`), `jack` (the only
JACK library is PipeWire's, built later), `libcaca` (not in the tree),
the Qt plugins, `rpicamsrc`, docs and examples.

## Tests

`meson test` runs with timeouts multiplied by 5. The UDP, RTP and RTSP
tests serve on loopback. The overlay test reads a JPEG via private
GdkPixbuf loader and MIME caches. The FLV suite skips `test_video_caps_late`,
which stalls waiting for a test-clock entry in the sandbox.
