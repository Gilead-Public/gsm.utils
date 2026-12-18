# Split GitHub references into their parts

Split GitHub references into their parts

## Usage

``` r
.match_github_refs(x)
```

## Arguments

- x:

  (`character`) Package references in pak syntax.

## Value

A data frame with columns `name`, `owner`, `repo`, `subdir`, `sep`,
`value` (empty strings for non-GitHub references), and `github`.
