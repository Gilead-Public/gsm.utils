# Install non-Gilead packages

Non-Gilead dependencies are installed in one call. Non-Gilead packages
from `pkg` join that call unless they need different `dependencies`.

## Usage

``` r
.install_other_deps(plan, lib, upgrade, ask, dependencies)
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

  (`boolean`) Whether to ask for confirmation before installing.

- dependencies:

  Dependency types to install for the local package or the packages in
  `pkg`. Accepts the same values as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html):
  `NA` (hard dependencies), `TRUE` (hard dependencies plus `Suggests`),
  `FALSE`, or a character vector of dependency types. Defaults to `TRUE`
  when `pkg` is `NULL` and `NA` otherwise. Indirect dependencies are
  always hard dependencies.

## Value

`NULL`, invisibly.
