# Run an installation plan

Run an installation plan

## Usage

``` r
.run_install_plan(plan, lib, upgrade, ask, dependencies)
```

## Arguments

- plan:

  (`list`) An installation plan from
  [`.plan_installs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-plan_installs.md).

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

A named character vector of pak's `lib_status` for each package in
`plan$installs` (such as `"new"`, `"update"`, or `"current"`), or `NULL`
if the user cancelled.
