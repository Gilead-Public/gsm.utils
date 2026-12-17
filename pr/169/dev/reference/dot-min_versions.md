# Find the highest minimum version of each dependency

Find the highest minimum version of each dependency

## Usage

``` r
.min_versions(deps)
```

## Arguments

- deps:

  (`data.frame`) Dependency rows (see
  [`.parse_dep_field()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_dep_field.md)).

## Value

A character vector of versions, named by package.
