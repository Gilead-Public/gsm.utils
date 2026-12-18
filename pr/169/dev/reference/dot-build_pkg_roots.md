# Build roots for requested packages

`local::` packages only count as `"local"` roots if their `Remotes`
include a Gilead reference; otherwise they're `"other"` roots, like
non-Gilead packages.

## Usage

``` r
.build_pkg_roots(pkg)
```

## Arguments

- pkg:

  (`character`) Package references to install, using the same syntax as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html).
  If `NULL` (default), installs the development dependencies of the
  local package at `root`, like
  [`pak::local_install_dev_deps()`](https://pak.r-lib.org/reference/local_install_dev_deps.html).

## Value

A list of roots with `kind` `"local"`, `"gilead"`, or `"other"`.
