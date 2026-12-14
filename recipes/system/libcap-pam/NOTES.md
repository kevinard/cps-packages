# system/libcap-pam

- Upstream: https://sites.google.com/site/fullycapable/ and
  https://git.kernel.org/pub/scm/libs/libcap/libcap.git
- Releases: https://www.kernel.org/pub/linux/libs/security/linux-privs/libcap2/
- Source: kernel.org's libcap2 directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/libcap.html#libcap-pam

The libcap tarball is also the source of `library/libcap`; this recipe
builds only its PAM module, as the book's "PAM module" section does. It
installs `pam_cap.so`, `/etc/security/capability.conf`, and an
`/etc/pam.d/system-auth` with `pam_cap.so` (optional) before
`pam_unix.so`. No other recipe ships `system-auth`.

## system-auth

`system-auth` is the tree's shared auth stack, so it also carries
`pam_faillock` (#31), as Arch's `system-auth` does:

```
auth optional pam_cap.so
auth required pam_faillock.so preauth
auth [success=1 default=bad] pam_unix.so
auth [default=die] pam_faillock.so authfail
auth required pam_faillock.so authsucc
```

This is the first example of pam_faillock(8) with its optional `preauth`
call added, so a locked account is refused before the password prompt.
The man page ends that example with `sufficient ... authsucc` and
`required pam_deny.so`; `required ... authsucc` gives the same result
without ending the stack early, so a service can still add `auth` lines
after `auth include system-auth`. With `authsucc` in place, pam_faillock
needs no `account` call: the man page asks for one only in stacks that
leave `authsucc` out, so `system-account` does not have it.

The limits are upstream's defaults: three consecutive failures within 15
minutes lock the account for 10 minutes, and root is never locked. They
come from `/usr/share/pam/security/faillock.conf`, Linux-PAM's vendor
copy; an administrator overrides them in `/etc/security/faillock.conf`
and unlocks an account with `faillock --user NAME --reset`. The tally
directory, `/run/faillock`, comes from `library/linux-pam`'s tmpfiles.d
file.

## Build

The script runs `make -C pam_cap` against the installed Linux-PAM and
removes anything under `/var`.

## Tests

`make -C pam_cap test` runs upstream's unprivileged module tests: it
builds and runs `test_pam_cap` (statically linked, with the user and
group lookups stubbed), links `testlink` against the module, and runs
`pam_cap.so` as an executable. `test_pam_cap` skips its privileged cases
itself when not run as root. `sudotest`, which checks the capability
changes for several users, needs root and does not run.
