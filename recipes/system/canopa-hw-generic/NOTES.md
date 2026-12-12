# system/canopa-hw-generic

Everything the hardware packages offer, for images that must boot on a
machine nobody chose them for: installer and live images, and
installations on unknown hardware. On top of the CPU, GPU and VM guest
packages it requires `system/linux-firmware`, Arch's default firmware set
(the Wi-Fi and Bluetooth firmware of Atheros, Broadcom, MediaTek and
Realtek, Cirrus and TI audio, and the rest), and SOF firmware for laptop
audio on Intel and AMD. The server-adapter firmware (LiquidIO, Marvell,
Mellanox, Netronome, QLogic) and Qualcomm SoC firmware stay optional, as
on Arch. `system/canopa-base/NOTES.md` describes the layers.

The VM guest daemons start only under their hypervisor, so this package
is safe on bare metal.
