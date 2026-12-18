# Collect the references requested by a root

Collect the references requested by a root

## Usage

``` r
.collect_root(state, root, types)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- root:

  (`list`) A single root.

- types:

  (`character`) Dependency types to follow, such as `"Imports"` or
  `"Config/Needs/website"`.

## Value

`NULL`, invisibly; `state` is updated.
