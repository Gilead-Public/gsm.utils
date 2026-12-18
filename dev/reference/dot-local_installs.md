# Choose local packages to install

Choose local packages to install

## Usage

``` r
.local_installs(roots, needed_by, min_versions, lib)
```

## Arguments

- roots:

  (`list`) Roots from
  [`.local_root()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-local_root.md)
  or
  [`.build_pkg_roots()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-build_pkg_roots.md).

- needed_by:

  (`list`) Gilead packages that need each local package, from
  [`.collect_needs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-collect_needs.md).

- min_versions:

  (`character`) Minimum versions of local packages, named by package,
  from
  [`.collect_needs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-collect_needs.md).

- lib:

  (`string`) Library to install packages into. Defaults to the first
  entry of [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

## Value

The local roots to install: `local::` requests, and local packages that
are needed but not installed (or installed at a version below the
required minimum).
