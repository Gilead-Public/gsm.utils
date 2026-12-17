# Add minimum versions to package references

Only plain package references (optionally with a `cran::`, `bioc::`, or
`standard::` prefix) are changed, to `<ref>@>=<version>`.

## Usage

``` r
.with_min_versions(refs, min_versions)
```

## Arguments

- refs:

  (`character`) Package references.

- min_versions:

  (`character`) Minimum versions, named by package, from
  [`.min_versions()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-min_versions.md).

## Value

`refs`, with version requirements added.
