# Use non-Gilead Remotes for dependencies

Use non-Gilead Remotes for dependencies

## Usage

``` r
.other_dep_refs(packages, other_remotes, min_versions)
```

## Arguments

- packages:

  (`character`) Needed non-Gilead packages.

- other_remotes:

  (`data.frame`) Non-Gilead `Remotes` from
  [`.collect_gilead_tree()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-collect_gilead_tree.md).

- min_versions:

  (`character`) Minimum versions, named by package, from
  [`.min_versions()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-min_versions.md).

## Value

A character vector of references, preferring `Remotes` requested by the
local package (or `pkg`), then the first found. Packages without
`Remotes` get a `@>=` requirement if they have a minimum version.
