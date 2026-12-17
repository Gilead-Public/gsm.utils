# Collect references from candidates until none are left to fetch

Only hard `Remotes` count, except for packages requested in `pkg`, which
use the requested dependency types (even if another reference wins).

## Usage

``` r
.collect_pending(state)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

## Value

`NULL`, invisibly; `state` is updated.
