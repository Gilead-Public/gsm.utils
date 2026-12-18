# Point a reference at a branch

Point a reference at a branch

## Usage

``` r
.branch_ref(ref, branch)
```

## Arguments

- ref:

  (`data.frame`) A single row from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

- branch:

  (`string`) The repository's default branch.

## Value

A one-row data frame like `ref`.
