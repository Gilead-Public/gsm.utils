# Find the packages needed by the roots

Find the packages needed by the roots

## Usage

``` r
.collect_needs(roots, descs, dep_types)
```

## Arguments

- roots:

  (`list`) Roots from
  [`.local_root()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-local_root.md)
  or
  [`.build_pkg_roots()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-build_pkg_roots.md).

- descs:

  (`list`) Parsed `DESCRIPTION`s of winning references, named by
  package.

- dep_types:

  (`list`) Dependency types to follow, with `direct` (for the roots) and
  `indirect` (for their dependencies) elements, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

## Value

A list with `gilead` (needed Gilead packages), `other` (needed
non-Gilead packages), `min_versions` (minimum versions of `other`; see
[`.min_versions()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-min_versions.md)),
`needed_by` (a list, named by local package, of Gilead packages that
hard-depend on it), and `local_min_versions` (minimum versions of local
packages required by those Gilead packages).
