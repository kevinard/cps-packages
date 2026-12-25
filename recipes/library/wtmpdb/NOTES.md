# library/wtmpdb

- Upstream: https://github.com/thkukuk/wtmpdb
- Releases: https://github.com/thkukuk/wtmpdb/releases
- Source: GitHub's archive of the release tag.

wtmpdb keeps the login history in an SQLite database,
`/var/lib/wtmpdb/wtmp.db`, with 64-bit timestamps.

## Login records without utmp

glibc's utmp, wtmp and lastlog records have 32-bit timestamps on x86_64, so
they end in 2038. Canopa writes none of them (#72), as Ubuntu:

| Old file | Said | Now | Read with |
| --- | --- | --- | --- |
| `/run/utmp` | who is logged in | logind's sessions (`pam_systemd`) | `who`, `users`, `pinky`, `uptime`, `w`, `loginctl` |
| `/var/log/wtmp` | logins, boots and shutdowns | `pam_wtmpdb` and `wtmpdb-update-boot.service` | `last`, `wtmpdb last` |
| `/var/log/lastlog` | each user's last login | `pam_lastlog2` (`system/util-linux-login`) | `lastlog2` |
| `/var/log/btmp` | failed logins | nothing of its own | the journal, `ausearch -m USER_AUTH -sv no` |

- `system/systemd` is built with `-Dutmp=false`, and `system/openssh` without
  its own utmp, wtmp and lastlog code.
- `login` and `agetty` have no such option. They still append to the old
  files, but only to files that exist, and nothing creates them now.
- `pam_lastlog2` and `pam_wtmpdb` are in the `login` and `sshd` stacks, not
  in the shared `system-session`, which `su`, `sudo` and systemd's user
  manager also run: those are not logins. The lines start with `-`, so an
  image without the module logs in as before.

`/run/utmp` itself still appears at boot until `system/kernel-initrd` is next
rebuilt: the systemd 262 in the published image creates it.

An upgraded machine keeps its old files. Import the history once, then
remove them, or `login` keeps writing to them:

```sh
wtmpdb import /var/log/wtmp
rm /var/log/wtmp /var/log/btmp
```

`lastlog2-import.service` imports `/var/log/lastlog` by itself.

## Build

- Two packages: `library/wtmpdb` (`libwtmpdb`) and `system/wtmpdb` (the
  command, `pam_wtmpdb`, the daemon and the units).
- `-Dcompat-symlink=true` installs `last` as a link to `wtmpdb`, in place of
  util-linux's, which reads only wtmp. `system/util-linux` is built with
  `--disable-last` since 2.42.4-10, so `lastb` is gone too.
- `-Daudit=enabled`: `wtmpdb boot` and `wtmpdb shutdown` send the
  `SYSTEM_BOOT` and `SYSTEM_SHUTDOWN` audit records that
  `systemd-update-utmp` sent before.
- `-Dwtmpdbd=enabled`: programs write through a small socket-activated
  daemon, so they need no write access to the database.
- The manual pages are DocBook 5 and upstream names the namespaced
  stylesheets; a `sed` points them at the ones the tree packages, which
  handle both.

`system/canopa-base` requires `system/wtmpdb` and enables
`wtmpdb-update-boot.service`, `wtmpdbd.socket` and `wtmpdb-rotate.timer`,
which moves entries older than 60 days to a dated database every month.

## Tests

`ninja test` runs upstream's suite, which works on databases it creates in
the build directory.
