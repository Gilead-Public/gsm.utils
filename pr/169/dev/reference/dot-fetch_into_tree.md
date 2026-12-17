# Fetch a DESCRIPTION and record the result

Fetch a DESCRIPTION and record the result

## Usage

``` r
.fetch_into_tree(state, ref)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- ref:

  (`data.frame`) A single row from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

## Value

A parsed `DESCRIPTION`, or `NULL` (with a warning) if it can't be
fetched.
