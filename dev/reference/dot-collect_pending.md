# Collect references from candidates until none are left to fetch

Only `Remotes` for indirect dependency types count, except for packages
requested in `pkg`, which also use the direct dependency types (even if
another reference wins).

## Usage

``` r
.collect_pending(state)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

## Value

`NULL`, invisibly; `state` is updated.
