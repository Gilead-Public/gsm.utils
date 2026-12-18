# Merge identical candidates

Merge identical candidates

## Usage

``` r
.dedupe_candidates(cands)
```

## Arguments

- cands:

  (`data.frame`) Candidates for a single package.

## Value

`cands` with one row per reference (the highest-ranked of identical
references), in the order found.
