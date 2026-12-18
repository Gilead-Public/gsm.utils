# Plan installation steps

Local packages are never installed from a remote reference. When `pkg`
is `NULL` and a Gilead package hard-depends on the local package (a
circular dependency), the local package is installed from `root` without
dependencies, but only if it isn't installed yet (or is installed at a
version below what the Gilead package requires).

## Usage

``` r
.plan_installs(roots, tree, resolved, dep_types, lib)
```

## Arguments

- roots:

  (`list`) Roots from
  [`.local_root()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-local_root.md)
  or
  [`.build_pkg_roots()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-build_pkg_roots.md).

- tree:

  (`list`) Collected references from
  [`.collect_gilead_tree()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-collect_gilead_tree.md).

- resolved:

  (`data.frame`) Winning references from
  [`.resolve_gilead_winners()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_gilead_winners.md).

- dep_types:

  (`list`) Dependency types to follow, with `direct` (for the roots) and
  `indirect` (for their dependencies) elements, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

- lib:

  (`string`) Library to install packages into. Defaults to the first
  entry of [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

## Value

A list with `other_roots` (non-Gilead references from `pkg`), `deps`
(non-Gilead dependency references), `min_versions` (minimum versions of
non-Gilead packages; see
[`.min_versions()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-min_versions.md)),
`gilead` (Gilead packages in installation order), `installs` (packages
to install without dependencies, in installation order; see
[`.install_rows()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-install_rows.md)),
and `dep_types`.
