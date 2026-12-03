# build/python

- Upstream: none; a metapackage of this tree
- Releases: none; the version changes only with the recipe
- Source: none

Python and pip on top of `build/base`, for Python modules. Recipes
request their build backend (setuptools, flit-core, hatchling...) as
well (`CONTRIBUTING.md`, "Toolchains"). The script checks that
`python3` and `pip3` run.
