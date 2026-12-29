# library/libpwquality

- Upstream: https://github.com/libpwquality/libpwquality
- Releases: https://github.com/libpwquality/libpwquality/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/libpwquality.html

## Build

As the book does, configure runs with `--disable-python-bindings` and the
bindings are built separately as a wheel with `pip3 wheel` (hence
`library/python-setuptools` in the toolchain). The wheel installs with
`--ignore-installed`, so the package still gets the module when the
toolchain already has it. The PAM module goes in `/usr/lib/security`.

The script writes the book's `/etc/pam.d/system-password`, which checks
new passwords with `pam_pwquality` against the cracklib dictionary
before `pam_unix`. The book also passes every quality setting as a module
argument; those match libpwquality's defaults (`minclass=1` is
satisfied by any password) and would override `/etc/security/pwquality.conf`
and `pwquality.conf.d`, so only `authtok_type`, `retry` and `dictpath`
stay on the line, and administrators and roles such as
`system/canopa-server-hardened` set the policy in those files. It deletes anything installed under `/var`; state
there is not packaged (docs/blfs-migration.md).

The recipe publishes `library/libpwquality` (the library, PAM module,
Python module, translations, sections 3 and 5 of the manual) and
`system/libpwquality-tools` (`pwmake`, `pwscore`, sections 1 and 8, and
the files under `/etc`, preserved on upgrade).

`library/libpwquality` requires `system/cracklib`, whose trigger builds the
dictionary on the installed system. The library links only to
`library/cracklib`, but it refuses every password while the dictionary is
missing, so users could not change theirs.

## Tests

None run: the book says libpwquality has no test suite.
