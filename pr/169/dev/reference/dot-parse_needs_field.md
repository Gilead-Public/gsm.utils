# Parse a `Config/Needs/*` field

These fields list package references, which pak follows only when their
type is requested in `dependencies`.

## Usage

``` r
.parse_needs_field(x, type)
```

## Arguments

- x:

  (`string`) Field value, or `NA`.

- type:

  (`string`) Dependency type, such as `"Imports"`.

## Value

A data frame with the columns of
[`.parse_dep_field()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_dep_field.md)
plus `ref` (the reference). `package` is the reference itself if the
package name can't be found.
