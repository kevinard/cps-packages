# system/canopa-live

What a live medium has on top of the system it installs: the installer, the
tools to repair a machine, and Wi-Fi. Give it to `canopa-tools iso` with
`--live`, so that none of it reaches the installed system:

```sh
tools/canopa-tools.sh iso --output canopa.iso --live system/canopa-live \
    system/canopa-server system/canopa-hw-generic
```

Add `apps/sbctl` to the packages to install, and the installer also offers
[Secure Boot](https://github.com/kevinard/canopa-install#secure-boot).

It is for media with `system/canopa-server`, whose systemd-networkd gives the
links their addresses. A desktop medium has NetworkManager, which would compete
with `iwd` for the Wi-Fi card, and needs its own answer.

## Contents

The manifest lists what `system/canopa-base` and `system/canopa-server` lack.
They already have the tools for Btrfs, FAT, LUKS and LVM, `efibootmgr`, `curl`,
`ssh` and Vim.

Left out on purpose:

- `system/nfs-utils` and `system/cifs-utils`: they bring Python and rpcbind, and
  `rsync` over SSH reaches most machines.
- tmux and other tools of canopa-extra, which builds on this tree.

## Wi-Fi

`iwd` connects, and systemd-networkd gets the address, as for Ethernet
(`89-canopa-wifi.network`, whose match is that of systemd's own
`80-wifi-station.network.example`). Networks joined on the live system are
forgotten at shutdown.

`usr/share/misc/motd` is the first message of the day `login` looks for. It
names the three commands that a new user cannot guess.
