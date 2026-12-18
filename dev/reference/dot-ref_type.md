# Classify references

Classify references

## Usage

``` r
.ref_type(parts)
```

## Arguments

- parts:

  (`data.frame`) Reference parts from
  [`.match_github_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-match_github_refs.md).

## Value

A character vector of types: `"pr"`, `"dev"`, `"main"`, `"release"`,
`"ref"`, `"default"` (no reference), or `NA` (not GitHub).
