# system/canopa-laptop

Install `system/canopa-laptop` for the Dell XPS 13 9315. It is the
desktop role (`system/canopa-desktop`, on `system/canopa-base`) with the
Intel CPU and GPU packages, SOF audio firmware for the SoundWire codecs,
and the laptop's power management: TLP with its power-profiles daemon,
thermald and system76-scheduler. `system/canopa-base/NOTES.md` describes
the layers.

Its preset enables those four daemons, which the XPS 9315's Arch
installation runs. `apps/canopa-laptop-desktop` adds the session.
Disk layout, account creation and greetd configuration belong to the
target installation.

Revision 3 replaced its own package list with the layers. It now also
brings the desktop role's audio, Bluetooth and printing packages.
