# List dependencies of the given types

List dependencies of the given types

## Usage

``` r
.desc_deps(desc, dep_types)
```

## Arguments

- desc:

  (`list`) A parsed `DESCRIPTION` from
  [`.parse_description()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_description.md),
  or `NULL`.

- dep_types:

  (`character`) Dependency types to follow for the roots, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

## Value

A character vector of package names.
