# library/perl-test-cmd

- Upstream: https://metacpan.org/release/Test-Cmd
- Releases: https://metacpan.org/dist/Test-Cmd
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.

Written for this tree as a test dependency of `library/lm-sensors`,
whose `make check` runs `lib/test/test-scanner.pl` with it; no book
page.

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, as in the other Perl recipes.

## Tests

`make test` runs the full suite. `t/pod.t` is a release test and skips
itself without `RELEASE_TESTING`.
