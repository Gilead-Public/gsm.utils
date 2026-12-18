# Keep the highest-ranked candidates

Keep the highest-ranked candidates

## Usage

``` r
.best_candidates(refs, failed)
```

## Arguments

- refs:

  (`data.frame`) Deduplicated candidates from
  [`.dedupe_candidates()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-dedupe_candidates.md).

- failed:

  (`character`) References whose `DESCRIPTION` couldn't be fetched.

## Value

The candidates in the best tier, with a `tier` column, in the order
found. Unavailable candidates are dropped unless nothing else is left.
