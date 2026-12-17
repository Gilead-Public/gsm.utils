# Select dependency rows of the given types

Select dependency rows of the given types

## Usage

``` r
.dep_rows(desc, dep_types)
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

The rows of `desc$deps` (see
[`.parse_dep_field()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_dep_field.md))
of `dep_types`.
