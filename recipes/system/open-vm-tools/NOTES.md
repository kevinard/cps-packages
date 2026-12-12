# system/open-vm-tools

- Upstream: https://github.com/vmware/open-vm-tools
- Releases: https://github.com/vmware/open-vm-tools/releases
- Source: the release tarball attached to the `stable-13.1.10` GitHub
  release.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/open-vm-tools

The VMware guest tools: `vmtoolsd` with its service plugins (guest info,
time sync, power operations, quiesced snapshots, guest operations),
`vmhgfs-fuse` for shared folders, `vmware-vmblock-fuse`, the command-line
tools, and the desktop plugins that `vmware-user` loads in a graphical
session (resolution setting, clipboard, drag and drop).

## Patches

- `0001-gcc16-const-strchr.patch`: Arch's `0001-open-vm-tools-gcc16.patch`
  with its paths shortened for `-p1`. Casts the results of `strchr()` and
  friends where they are assigned to non-const pointers; glibc 2.43 and
  later return `const char *` for a const argument (C23), and GCC 16
  rejects the assignment. Not upstream.

Arch's other two patches change vgauth, which is not built here.

## Build

Configured as Arch does (no kernel modules, udev rules in `/usr/lib`,
FUSE 3, GTK 3 and gtkmm 3 for the desktop plugins), with these
differences:

- `--disable-vgauth`: VMware Guest Authentication (`VGAuthService`, SAML
  tokens for guest operations) needs xmlsec1, which is not packaged.
  Guest operations still authenticate with user name and password through
  PAM.
- `--disable-deploypkg`: guest customization from vCenter needs libmspack,
  which is not packaged.
- `--disable-containerinfo`, as Arch gets by not having gRPC.
- No API documentation (Doxygen) and no static libraries.

The desktop plugins needed only packaged libraries (gtk3, gtkmm3, the X
libraries), so they are included. Arch's `libdnet`, `uriparser` and `icu`
dependencies are not used: open-vm-tools builds without libdnet on Linux,
and this configuration uses neither uriparser nor ICU.

The package requires iproute2, procps-ng and which for the
power-operation and network scripts and `vm-support`, as Arch does
(Arch's `lsb-release` is left out: guest info reads `/etc/os-release`).

`vmware-user-suid-wrapper` is setuid root (Arch sets 7755): it opens the
vmblock device as root, then drops privileges and starts `vmtoolsd -n
vmusr`.

## Files

- The units are Arch's `vmtoolsd.service` and
  `vmware-vmblock-fuse.service`, both conditioned on VMware
  virtualization; both declare `preset`.
- `/etc/vmware-tools` holds the power-operation scripts and
  `tools.conf.example`, preserved: vmtoolsd looks for them only there.
- `/etc/pam.d/vmtoolsd` uses this tree's `system-*` stacks instead of
  Arch's `system-services` (there is no such stack here, and libpam has no
  vendor directory).
- `/etc/xdg/autostart/vmware-user.desktop` starts the desktop plugins.

## Tests

None run: upstream's tests are built only with CUnit, which is not
packaged.
