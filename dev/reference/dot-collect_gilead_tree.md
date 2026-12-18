# Collect all Gilead references in a dependency tree

Collect all Gilead references in a dependency tree

## Usage

``` r
.collect_gilead_tree(roots, dep_types)
```

## Arguments

- roots:

  (`list`) Roots from
  [`.local_root()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-local_root.md)
  or
  [`.build_pkg_roots()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-build_pkg_roots.md).

- dep_types:

  (`list`) Dependency types to follow, with `direct` (for the roots) and
  `indirect` (for their dependencies) elements, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

## Value

A list with `candidates` (a data frame of Gilead references and who
requested them), `descs` (parsed `DESCRIPTION`s keyed by reference),
`failed` (references whose `DESCRIPTION` couldn't be fetched), and
`other_remotes` (non-Gilead `Remotes` entries).
