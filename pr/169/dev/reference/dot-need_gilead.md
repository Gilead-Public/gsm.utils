# Record the packages needed by a Gilead package

Also records which local packages it hard-depends on, and their minimum
versions.

## Usage

``` r
.need_gilead(state, package, dep_types)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- package:

  (`string`) A Gilead package.

- dep_types:

  (`character`) Dependency types to follow for the roots, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

## Value

`NULL`, invisibly; `state` is updated.
