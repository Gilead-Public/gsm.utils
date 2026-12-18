# List dependencies of the given types

List dependencies of the given types

## Usage

``` r
.desc_deps(desc, types)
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

A character vector of package names.
