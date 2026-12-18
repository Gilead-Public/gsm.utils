# Plan pak calls for non-Gilead packages

Non-Gilead dependencies are installed in one call that follows the
indirect dependency types. Non-Gilead packages from `pkg` join that call
unless they need different `dependencies`. The first call includes a
`deps::` reference for minimum versions of packages in either call (see
[`.requirements_ref()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-requirements_ref.md))
if needed. If the indirect types don't include `Imports` (where the
minimum versions are listed), the `deps::` reference gets its own call
instead, which also installs the packages with minimum versions.

## Usage

``` r
.other_calls(plan, dependencies, dir)
```

## Arguments

- plan:

  (`list`) An installation plan from
  [`.plan_installs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-plan_installs.md).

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

- dir:

  (`string`) Directory for the `DESCRIPTION` file of
  [`.requirements_ref()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-requirements_ref.md).

## Value

A list of calls, each a list with `pkg` and `dependencies`.
