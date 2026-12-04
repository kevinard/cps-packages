# library/ruby-wisper

- Upstream: https://github.com/krisleech/wisper
- Releases: https://rubygems.org/gems/wisper
- Source: rubygems.org

Written for this tree: a dependency of `library/ruby-tty-reader`; no book page.

## Build

The gemspec takes its file list from `git ls-files`, so the repository's
`bin/console` and `bin/setup` helpers became gem executables; the
script removes their `/usr/bin` wrappers.

## Tests

Not run. The gem includes the suite (`spec/`), but it runs with RSpec,
and its `spec_helper.rb` loads coveralls; the tree packages neither.

## License

The gem ships no license file; its README.md carries the MIT notice, which
the script installs as `LICENSE`.
