# Select dependency rows of the given types

Select dependency rows of the given types

## Usage

``` r
.dep_rows(desc, types)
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

The rows of `desc$deps` (see
[`.parse_dep_field()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_dep_field.md))
of `types`.
