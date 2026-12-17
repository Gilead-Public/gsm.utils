# Split a comma-separated DESCRIPTION field

Split a comma-separated DESCRIPTION field

## Usage

``` r
.split_dep_field(x, strip_versions = TRUE)
```

## Arguments

- x:

  (`string`) Field value, or `NA`.

- strip_versions:

  (`boolean`) Whether to drop version requirements and `R`.

## Value

A character vector of unique entries.
