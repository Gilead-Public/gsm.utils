# Build roots for requested packages

`local::` packages only count as `"local"` roots if their `Remotes` (or
`Config/Needs/*` references of the requested `dep_types`) include a
Gilead reference; otherwise they're `"other"` roots, like non-Gilead
packages.

## Usage

``` r
.build_pkg_roots(pkg, dep_types)
```

## Arguments

- pkg:

  (`character`) Package references to install, using the same syntax as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html).
  If `NULL` (default), installs the development dependencies of the
  local package at `root`, like
  [`pak::local_install_dev_deps()`](https://pak.r-lib.org/reference/local_install_dev_deps.html).

- dep_types:

  (`list`) Dependency types to follow, with `direct` (for the roots) and
  `indirect` (for their dependencies) elements, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

## Value

A list of roots with `kind` `"local"`, `"gilead"`, or `"other"`.
