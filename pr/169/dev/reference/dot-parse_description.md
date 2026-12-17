# Parse DESCRIPTION contents

Parse DESCRIPTION contents

## Usage

``` r
.parse_description(dcf)
```

## Arguments

- dcf:

  (`matrix`) A matrix as returned by
  [`read.dcf()`](https://rdrr.io/r/base/dcf.html).

## Value

A list with `package`, `deps` (a data frame with `package` and `type`
columns), and `remotes` (a character vector).
