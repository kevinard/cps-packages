# library/lm-sensors

- Upstream: https://hwmon.wiki.kernel.org/ and
  https://github.com/hramrach/lm-sensors
- Releases: https://github.com/hramrach/lm-sensors/tags
- Source: the `V3-6-2` tag archive from `github.com/hramrach/lm-sensors`,
  the repository the book downloads from.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/lm-sensors.html#lm_sensors

## Build

- The toolchain requests `devel/bison` and `devel/flex`, which generate
  the configuration file parser.
- `BUILD_STATIC_LIB=0`: no static library.
- Two packages: `library/lm-sensors` (`libsensors`, headers,
  documentation, sections 3 and 5 of the manual) and `system/lm-sensors`
  (`sensors`, `sensors-detect` and the other tools, `/etc/sensors3.conf`
  and `/etc/sensors.d`, sections 1 and 8 of the manual).

## Tests

`make check` runs `lib/test/test-scanner.pl`, which feeds each
`lib/test/*.conf` to `test-scanner` with Perl's `Test::Cmd`
(`library/perl-test-cmd`) and checks the exit status, stdout against
`*.conf.stdout`, and an empty stderr. The toolchain requests
`devel/perl` and `library/perl-test-cmd` for it. The book says there is
no test suite. Sensor probing needs real hardware and is not tested.
