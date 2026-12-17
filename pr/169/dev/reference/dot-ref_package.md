# Find the package name of each reference

For non-GitHub references without a `<package>=` prefix, the name is
inferred from the last component of the reference, as pak does for git
remotes (see
[`.guess_ref_package()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-guess_ref_package.md)).

## Usage

``` r
.ref_package(x, parts)
```

## Arguments

- x:

  (`character`) Package references in pak syntax.

- parts:

  (`data.frame`) Reference parts from
  [`.match_github_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-match_github_refs.md).

## Value

A character vector of package names (`NA` when unknown).
