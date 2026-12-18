# Confirm the installation plan

Doesn't ask if there's nothing to install.

## Usage

``` r
.confirm_installs(calls, refs, lib, upgrade)
```

## Arguments

- calls:

  (`list`) pak calls for non-Gilead packages, from
  [`.other_calls()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-other_calls.md).

- refs:

  (`character`) Gilead and local references to install without
  dependencies.

- lib:

  (`string`) Library to install packages into. Defaults to the first
  entry of [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

- upgrade:

  (`boolean`) Whether to upgrade non-Gilead packages to their latest
  available versions. Defaults to `TRUE` when `pkg` is `NULL` and
  `FALSE` otherwise, matching
  [`pak::pak()`](https://pak.r-lib.org/reference/pak.html). Winning
  Gilead references are always installed at their current commit.

## Value

`TRUE` if the user wants to continue.
