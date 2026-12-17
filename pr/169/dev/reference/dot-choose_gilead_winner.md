# Choose a winning reference for one Gilead package

Choose a winning reference for one Gilead package

## Usage

``` r
.choose_gilead_winner(cands, failed = character())
```

## Arguments

- cands:

  (`data.frame`) Candidates for a single package.

- failed:

  (`character`) References whose `DESCRIPTION` couldn't be fetched.

## Value

A one-row data frame (see
[`.resolve_gilead_winners()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_gilead_winners.md)).
