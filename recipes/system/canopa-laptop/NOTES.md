# system/canopa-laptop

Install `system/canopa-laptop` for the Dell XPS 9315 boot and networking
stack. It pulls in systemd-boot, ukify, dracut, Plymouth, tools for a
LUKS2-encrypted Btrfs root, Intel microcode and firmware, and NetworkManager.
The firmware selection covers the Intel graphics, Wi-Fi, Bluetooth and
SOF audio on this laptop. The profile includes user administration
tools, CA certificates and time zone data.

Install `apps/canopa-laptop-desktop` to add the Canopa session, the
greetd and oo7 integration, the Intel VA-API driver and PipeWire audio.
The manifests only request packages. Disk layout, account creation,
greetd configuration and service enablement belong to the target
installation.
