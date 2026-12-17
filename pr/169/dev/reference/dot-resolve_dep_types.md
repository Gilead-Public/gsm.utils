# Convert pak's `dependencies` argument to dependency types

Convert pak's `dependencies` argument to dependency types

## Usage

``` r
.resolve_dep_types(dependencies)
```

## Arguments

- dependencies:

  Dependency types to install for the local package or the packages in
  `pkg`. Accepts the same values as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html):
  `NA` (hard dependencies), `TRUE` (hard dependencies plus `Suggests`),
  `FALSE`, or a character vector of dependency types. Defaults to `TRUE`
  when `pkg` is `NULL` and `NA` otherwise. Indirect dependencies are
  always hard dependencies.

## Value

A character vector of dependency types.
