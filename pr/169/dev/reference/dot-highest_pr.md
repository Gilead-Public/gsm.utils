# Find the highest-numbered pull request

Find the highest-numbered pull request

## Usage

``` r
.highest_pr(best)
```

## Arguments

- best:

  (`data.frame`) Candidates from
  [`.best_candidates()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-best_candidates.md).

## Value

The row number of the highest pull request, or `1` if there are no pull
requests.
