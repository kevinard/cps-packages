# system/canopa-gpu-amd

The `system/canopa-*` packages compose an installation in three layers:

- `system/canopa-base`: boot and base system, the same on every machine.
- A role on top of it: `system/canopa-desktop` or `system/canopa-server`.
- Hardware: `system/canopa-cpu-{intel,amd}`, `system/canopa-gpu-{intel,amd,nvidia}`
  and `system/canopa-vm-guest`, or `system/canopa-hw-generic` for all of them
  (installer and live images, unknown machines).

`system/canopa-laptop` is one concrete machine, the Dell XPS 9315.

amdgpu firmware for GCN and later, radeon firmware for older cards, and
Mesa (radeonsi, RADV, and VA-API through radeonsi).
