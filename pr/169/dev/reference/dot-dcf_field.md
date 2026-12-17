# Read a DESCRIPTION field

Read a DESCRIPTION field

## Usage

``` r
.dcf_field(dcf, name)
```

## Arguments

- dcf:

  (`matrix`) A matrix as returned by
  [`read.dcf()`](https://rdrr.io/r/base/dcf.html).

- name:

  (`string`) Field name.

## Value

The field value, or `NA` if it's missing.
