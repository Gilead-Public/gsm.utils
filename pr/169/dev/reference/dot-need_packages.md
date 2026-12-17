# Record needed packages

New Gilead packages are queued so their own dependencies are found.

## Usage

``` r
.need_packages(state, deps)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- deps:

  (`character`) Needed packages.

## Value

`NULL`, invisibly; `state` is updated.
