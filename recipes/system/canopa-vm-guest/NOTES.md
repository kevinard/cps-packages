# system/canopa-vm-guest

The headless guest side of the common hypervisors: the QEMU guest agent for
QEMU/KVM, headless open-vm-tools for VMware, and the Hyper-V KVP and VSS
daemons. The kernel already has the paravirtual drivers (virtio, vmw_*, hv_*,
and VirtualBox's vboxguest); VirtualBox's userspace tools are not packaged.
`system/spice-vdagent` (X11/GTK3 SPICE clipboard and resize agent) moved to
`cps-packages-extra` so the hardware-generic layer does not pull X11/GTK3
desktop dependencies.

Its preset enables the VMware and Hyper-V daemons. They are safe on bare
metal and under other hypervisors: their units carry
`ConditionVirtualization=vmware` or a condition on the Hyper-V VMBus
device. `qemu-ga` has no `[Install]` section; udev starts it when QEMU's
virtio-serial port appears. Mesa's svga and virgl/Venus drivers
(`library/mesa`) cover the guest graphics. `system/canopa-base/NOTES.md`
describes the layers.
