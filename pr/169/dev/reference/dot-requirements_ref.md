# Write a DESCRIPTION that requires minimum versions

pak doesn't support version ranges in references (such as
`pkg@>=1.0.0`), but it does respect version requirements of a `deps::`
reference.

## Usage

``` r
.requirements_ref(refs, min_versions, dir)
```

## Arguments

- refs:

  (`character`) Package references in one pak call.

- min_versions:

  (`character`) Minimum versions, named by package, from
  [`.min_versions()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-min_versions.md).

- dir:

  (`string`) Directory to write the `DESCRIPTION` to.

## Value

A `deps::` reference, or `NULL` if no package in `refs` has a minimum
version.
