# Parse a DESCRIPTION dependency field

Parse a DESCRIPTION dependency field

## Usage

``` r
.parse_dep_field(x, type)
```

## Arguments

- x:

  (`string`) Field value, or `NA`.

- type:

  (`string`) Dependency type, such as `"Imports"`.

## Value

A data frame with columns `package`, `type`, and `version` (the minimum
version from a `>=` requirement, or `NA`), excluding `R`.
