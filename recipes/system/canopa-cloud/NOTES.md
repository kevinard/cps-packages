# system/canopa-cloud

Sets up a server at first boot from what its cloud provider knows about it:
hostname, SSH key, and the user data that its owner typed in (#112). systemd
does the work, with [system credentials][credentials] that `systemd-imds`
fetches from the provider's metadata service. This package adds the default user
and the one step that systemd leaves out. It goes on top of
`system/canopa-server`, in images for cloud servers.

The image needs the kernel option `systemd.firstboot=no`. Without it, the first
boot stops at a prompt on the console for whatever the metadata leaves out.

systemd recognises the provider from the machine's firmware. The list is
`40-imds.hwdb`: AWS, Azure, Google Cloud, Hetzner, OpenStack, Oracle, Scaleway,
Vultr, Alibaba and Tencent. It knows no SSH key for Google Cloud and Scaleway,
whose servers need one in the user data. On any other machine nothing is
requested, unless the kernel command line names a server:

```text
systemd.imds=1 systemd.imds.data_url=http://192.0.2.1/metadata systemd.imds.address_ipv4=192.0.2.1 systemd.imds.key.hostname=/hostname systemd.imds.key.ssh_key=/ssh-key systemd.imds.key.userdata=/userdata
```

[credentials]: https://www.freedesktop.org/software/systemd/man/latest/systemd.system-credentials.html

## The default user

`canopa` gets the provider's SSH key. It has no password, so it uses `sudo`
without one, as the default user of other distributions' cloud images does.
systemd gives the key to `root` as well, but `system/openssh` keeps `root` from
logging in.

## User data

A JSON object with credentials. This one adds a user who logs in with a key and
types a password for `sudo`:

```json
{
  "systemd.credentials": [
    {"name": "firstboot.timezone", "text": "Europe/Paris"},
    {"name": "sysusers.extra", "text": "u ada 1001 \"Ada\" /home/ada /usr/bin/bash\nm ada wheel\n"},
    {"name": "passwd.hashed-password.ada", "text": "$6$..."},
    {"name": "tmpfiles.extra", "text": "d /home/ada 0700 ada ada\nd /home/ada/.ssh 0700 ada ada\nf /home/ada/.ssh/authorized_keys 0600 ada ada - ssh-ed25519 AAAA...\n"}
  ]
}
```

`openssl passwd -6` prints a password hash.

Every user and program on the server can read the metadata, user data included, as
with most distributions' cloud images. Don't put secrets in it. A password hash can
be attacked offline, so use a long random password, or only SSH keys.

These credentials work: `firstboot.*`, `passwd.*`, `sysusers.extra`,
`tmpfiles.extra`, `login.motd`, `login.issue`, `network.hosts`,
`ssh.authorized_keys.root`, and any that a service imports itself. `network.*`,
`sysctl.extra`, `fstab.extra` and `systemd.extra-unit.*` do nothing here: systemd
reads them before the network is up. `#cloud-config` files are ignored.

The metadata is read again at each boot, but existing users and files are left
alone.

## How it works

`canopa-cloud-import.service` waits for the network and writes the credentials to
`/run/credstore`. `canopa-cloud.service` then runs `systemd-firstboot`,
`systemd-sysusers` and `systemd-tmpfiles`, which ran without them during early
boot. `sshd` starts after both. A service that imports a credential itself needs
`After=canopa-cloud.service`. If the provider doesn't answer, the import fails
after about 40 seconds and the boot continues.

systemd can import the metadata itself, but not in a way that fits here. By
default it does so in the initramfs, and ours has no network, on purpose. With
`systemd.imds.import=1` it does so during early boot, which then waits for the
network, while a firewall such as `nftables.service` starts after early boot and
before the network. systemd breaks that cycle by dropping a unit: on
`system/canopa-server-hardened` it dropped the import, and nothing says that it
will not drop the firewall. Don't set that option.

`70-canopa-cloud.conf` is for `system/canopa-server-hardened`. It sets
`net.ipv4.conf.all.rp_filter` to 1, which overrides what systemd sets on the link
to the metadata service, and the kernel then drops the replies.

## Tests

Checked in QEMU with a stand-in for Hetzner's metadata service, on
`system/canopa-server` and on `system/canopa-server-hardened`:

- the hostname, time zone, provider's key and the user data above are applied;
- `root` can't log in;
- a second boot keeps a changed hostname, `authorized_keys` and the passwords;
- a machine without a provider requests nothing;
- a server named on the kernel command line works, without a known provider;
- a provider that never answers delays `sshd`, but doesn't stop it.

No real provider has been tried yet.
