# system/canopa-vm-guest

The guest side of the common hypervisors: the QEMU guest agent and SPICE
agent (clipboard, display resize) for QEMU/KVM, open-vm-tools for VMware,
and the Hyper-V KVP and VSS daemons. The kernel already has the
paravirtual drivers (virtio, vmw_*, hv_*, and VirtualBox's vboxguest);
VirtualBox's userspace tools are not packaged.

Its preset enables the VMware and Hyper-V daemons. They are safe on bare
metal and under other hypervisors: their units carry
`ConditionVirtualization=vmware` or a condition on the Hyper-V VMBus
device. `qemu-ga` and `spice-vdagentd` have no `[Install]` section; udev
starts them when QEMU's virtio-serial ports appear. Mesa's svga and
virgl/Venus drivers (`library/mesa`) cover the guest graphics.
`system/canopa-base/NOTES.md` describes the layers.
