# Fetch the DESCRIPTION of a GitHub reference

Fetch the DESCRIPTION of a GitHub reference

## Usage

``` r
.fetch_gilead_description(ref)
```

## Arguments

- ref:

  (`data.frame`) A single row from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

## Value

A parsed `DESCRIPTION` (see
[`.parse_description()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_description.md)).
