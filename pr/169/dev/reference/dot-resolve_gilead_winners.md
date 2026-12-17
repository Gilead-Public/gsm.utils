# Choose a winning reference for each Gilead package

Choose a winning reference for each Gilead package

## Usage

``` r
.resolve_gilead_winners(candidates, failed = character())
```

## Arguments

- candidates:

  (`data.frame`) Candidates from
  [`.collect_gilead_tree()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-collect_gilead_tree.md).

- failed:

  (`character`) References whose `DESCRIPTION` couldn't be fetched.

## Value

A data frame with one row per package.
