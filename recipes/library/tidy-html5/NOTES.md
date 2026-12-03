# library/tidy-html5

- Upstream: https://www.html-tidy.org/ and https://github.com/htacg/tidy-html5
- Releases: https://github.com/htacg/tidy-html5/tags
- Source: GitHub's archive of the `5.8.0` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/tidy-html5.html#tidy-html5

The recipe publishes `library/tidy-html5` (libtidy and headers) and
`apps/tidy-html5` (`tidy` and `tab2space`).

## Patches

- `0001-tidy-html5-5-8-0-cmake4-fixes-1.patch`: BLFS's patch. CMake 4
  dropped compatibility with projects that require a version below 3.5;
  the patch raises the minimum version range and fixes the custom
  commands that build the manual pages. Submitted upstream as
  https://github.com/htacg/tidy-html5/pull/1140.

## Build

`BUILD_TAB2SPACE=ON` builds `tab2space`, which the script installs by
hand; the static `libtidy.a` is removed. Both follow the book.

## Tests

None run. The book says there is no test suite, but upstream ships a
regression suite in `regression_testing/` (Ruby, with the `thor` and
`tty-editor` gems), which is not run yet.
