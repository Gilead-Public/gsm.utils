# Collect the references requested by a root

Collect the references requested by a root

## Usage

``` r
.collect_root(state, root, dep_types)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- root:

  (`list`) A single root.

- dep_types:

  (`character`) Dependency types to follow for the roots, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

## Value

`NULL`, invisibly; `state` is updated.
