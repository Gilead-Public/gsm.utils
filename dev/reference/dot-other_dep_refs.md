# Use non-Gilead Remotes for dependencies

Use non-Gilead Remotes for dependencies

## Usage

``` r
.other_dep_refs(packages, other_remotes)
```

## Arguments

- packages:

  (`character`) Needed non-Gilead packages.

- other_remotes:

  (`data.frame`) Non-Gilead `Remotes` from
  [`.collect_gilead_tree()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-collect_gilead_tree.md),
  from the local packages and needed winning references only.

## Value

A character vector of references, preferring `Remotes` requested by the
local package (or `pkg`), then the first found.
