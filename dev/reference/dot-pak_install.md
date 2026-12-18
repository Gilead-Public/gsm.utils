# Install packages with pak

Install packages with pak

## Usage

``` r
.pak_install(pkg, lib, upgrade, ask, dependencies)
```

## Arguments

- pkg:

  (`character`) Package references to install, using the same syntax as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html).
  If `NULL` (default), installs the development dependencies of the
  local package at `root`, like
  [`pak::local_install_dev_deps()`](https://pak.r-lib.org/reference/local_install_dev_deps.html).

- lib:

  (`string`) Library to install packages into. Defaults to the first
  entry of [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

- upgrade:

  (`boolean`) Whether to upgrade non-Gilead packages to their latest
  available versions. Defaults to `TRUE` when `pkg` is `NULL` and
  `FALSE` otherwise, matching
  [`pak::pak()`](https://pak.r-lib.org/reference/pak.html). Winning
  Gilead references are always installed at their current commit.

- ask:

  (`boolean`) Whether to list what will be installed and ask for
  confirmation in the console before installing anything.

- dependencies:

  Dependency types to install for the local package or the packages in
  `pkg`. Accepts the same values as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html)
  (see [dependency
  types](https://pak.r-lib.org/reference/package-dependency-types.html)):
  `NA` (hard dependencies), `TRUE` (hard dependencies plus `Suggests`),
  `FALSE`, a character vector of dependency types (such as
  `c("hard", "Config/Needs/website")`), or a list with `direct` and
  `indirect` dependency types. Defaults to `TRUE` when `pkg` is `NULL`
  and `NA` otherwise. Unless you use a list, indirect dependencies are
  hard dependencies.

## Value

The result of
[`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html).
