# Warn about conflicting references

Warn about conflicting references

## Usage

``` r
.warn_conflict(best, winner)
```

## Arguments

- best:

  (`data.frame`) Candidates from
  [`.best_candidates()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-best_candidates.md).

- winner:

  (`integer`) Row number of the winner.

## Value

`NULL`, invisibly, after signalling a warning of class
`gsm.utils-warning-pkg_conflict`.
