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
