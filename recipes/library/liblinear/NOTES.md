# library/liblinear

- Upstream: https://www.csie.ntu.edu.tw/~cjlin/liblinear/ and https://github.com/cjlin1/liblinear
- Releases: https://github.com/cjlin1/liblinear/tags
- Source: GitHub's archive of the `v250` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/liblinear.html

## Build

There is no install target. As the book does, the script builds only the
library (`make lib`) and installs `linear.h`, `liblinear.so.6` and the
`liblinear.so` link by hand.

## Tests

None run: the book says the package has no test suite.
