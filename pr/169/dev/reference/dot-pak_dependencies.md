# Build pak's `dependencies` argument for dependencies

Build pak's `dependencies` argument for dependencies

## Usage

``` r
.pak_dependencies(types)
```

## Arguments

- types:

  (`character`) Dependency types to follow, such as `"Imports"` or
  `"Config/Needs/website"`.

## Value

`NA` for hard dependencies, `FALSE` for none, and otherwise a list that
follows `types` for the packages and their dependencies.
