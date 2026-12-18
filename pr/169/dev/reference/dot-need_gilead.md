# Record the packages needed by a Gilead package

Also records which local packages it hard-depends on, and their minimum
versions.

## Usage

``` r
.need_gilead(state, package, types)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- package:

  (`string`) A Gilead package.

- types:

  (`character`) Dependency types to follow, such as `"Imports"` or
  `"Config/Needs/website"`.

## Value

`NULL`, invisibly; `state` is updated.
