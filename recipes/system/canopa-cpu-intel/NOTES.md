# system/canopa-cpu-intel

The `system/canopa-*` packages compose an installation in three layers:

- `system/canopa-base`: boot and base system, the same on every machine.
- A role on top of it: `system/canopa-desktop` or `system/canopa-server`.
- Hardware: `system/canopa-cpu-{intel,amd}`, `system/canopa-gpu-{intel,amd,nvidia}`
  and `system/canopa-vm-guest`, or `system/canopa-hw-generic` for all of them
  (installer and live images, unknown machines).

`system/canopa-laptop` is one concrete machine, the Dell XPS 9315.

Intel microcode, loaded early from the initramfs that `system/dracut`
builds, and Intel's platform firmware (ISH sensor hub, IPU camera, audio
DSP), which `system/linux-firmware-intel` ships with the GPU and Wi-Fi
firmware.
