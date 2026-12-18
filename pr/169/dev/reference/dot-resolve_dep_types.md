# Convert pak's `dependencies` argument to dependency types

Mirrors pak's interpretation (see
<https://pak.r-lib.org/reference/package-dependency-types.html>).

## Usage

``` r
.resolve_dep_types(dependencies)
```

## Arguments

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

A list with `direct` and `indirect` dependency types (character
vectors).
