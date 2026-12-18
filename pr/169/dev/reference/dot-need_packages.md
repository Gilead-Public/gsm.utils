# Record needed packages

Gilead packages not yet followed as dependencies are queued so their own
dependencies (of the indirect types) are found, even if they're also in
`pkg`. Version requirements of non-Gilead packages are recorded.

## Usage

``` r
.need_packages(state, deps)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- deps:

  (`data.frame`) Needed packages, from
  [`.dep_rows()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-dep_rows.md).

## Value

`NULL`, invisibly; `state` is updated.
