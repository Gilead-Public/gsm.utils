# Find the package name of each reference

Find the package name of each reference

## Usage

``` r
.ref_package(x, parts)
```

## Arguments

- x:

  (`character`) Package references in pak syntax.

- parts:

  (`data.frame`) Reference parts from
  [`.match_github_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-match_github_refs.md).

## Value

A character vector of package names (`NA` when unknown).
