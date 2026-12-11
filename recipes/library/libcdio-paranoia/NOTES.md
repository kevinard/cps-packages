# library/libcdio-paranoia

- Upstream: https://www.gnu.org/software/libcdio/ (repository: https://github.com/rocky/libcdio-paranoia)
- Releases: https://ftp.gnu.org/gnu/libcdio/
- Source: the GNU mirrors.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/libcdio.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libcdio-paranoia

## Build

`--disable-static`. The recipe publishes `library/libcdio-paranoia`
(`libcdio_cdda`, `libcdio_paranoia`) and `apps/libcdio-paranoia-tools`
(`cd-paranoia`).

## Tests

`make check` runs the suite on its CD images, except
`check_start_track_not_one.sh`: with libcdio 2.2 and later the image it
reads starts at a different track, and upstream disables the test in
commit 53718dbe ("Adjust for newer libcdio"), which Arch applies by
checking out that commit's `test/`. The script makes the test exit 77
(skipped) instead, so the release's own build files are kept.
The TOC test uses the Makefile's `DATA_DIR` to find the packaged fixtures.
The audio cues use the release's fixture filenames, and the endian test
updates the cue after each byte swap to point to the new image.
`testparanoia` skips itself when the sandbox has no physical CD drive.
