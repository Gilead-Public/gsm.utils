# List package references from `Config/Needs/*` fields

List package references from `Config/Needs/*` fields

## Usage

``` r
.needs_refs(desc, types)
```

## Arguments

- desc:

  (`list`) A parsed `DESCRIPTION` from
  [`.parse_description()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_description.md),
  or `NULL`.

- types:

  (`character`) Dependency types to follow, such as `"Imports"` or
  `"Config/Needs/website"`.

## Value

A character vector of references of `types` that are more than a package
name (such as `r-lib/pkgdown`).
