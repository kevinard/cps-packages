# devel/ninja

- Upstream: https://ninja-build.org/ (repository: https://github.com/ninja-build/ninja)
- Releases: https://github.com/ninja-build/ninja/tags
- Sources:
  - GitHub's archive of the `v1.13.2` tag.
  - GitHub's archive of GoogleTest's `v1.16.0` tag, the version upstream
    Ninja selects for its tests.
- Book: LFS 13.1-systemd, section 8.20 (`docs/lfs-packages.tsv`)

## Build

As LFS does, the `sed` makes Ninja honor `NINJAJOBS` for its default job
count, and `configure.py --bootstrap` builds it without an existing
Ninja. The bash and zsh completions are installed as LFS does.

## Tests

The full upstream `ninja_test` suite runs, built against the pinned
GoogleTest source (`--gtest-source-dir`).
