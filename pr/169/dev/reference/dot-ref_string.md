# Build canonical reference strings

Build canonical reference strings

## Usage

``` r
.ref_string(x, parts)
```

## Arguments

- x:

  (`character`) Package references in pak syntax.

- parts:

  (`data.frame`) Reference parts from
  [`.match_github_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-match_github_refs.md).

## Value

A character vector of references without package names or a `github::`
prefix.
