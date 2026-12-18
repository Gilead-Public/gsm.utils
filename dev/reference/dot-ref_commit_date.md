# Find the commit date of a reference

Find the commit date of a reference

## Usage

``` r
.ref_commit_date(ref)
```

## Arguments

- ref:

  (`data.frame`) A single row from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

## Value

A `POSIXct` date, or `NA` if it can't be determined.
