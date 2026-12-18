# Parse DESCRIPTION contents

Parse DESCRIPTION contents

## Usage

``` r
.parse_description(dcf)
```

## Arguments

- dcf:

  (`matrix`) A matrix as returned by
  [`read.dcf()`](https://rdrr.io/r/base/dcf.html).

## Value

A list with `package`, `deps` (a data frame with `package`, `type`, and
`version` columns; see
[`.parse_dep_field()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_dep_field.md)),
`remotes` (a character vector), and `needs` (references in
`Config/Needs/*` fields; see
[`.parse_needs_field()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_needs_field.md)).
