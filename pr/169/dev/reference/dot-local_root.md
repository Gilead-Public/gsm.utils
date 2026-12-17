# Build a root for a local package

Build a root for a local package

## Usage

``` r
.local_root(path, install_ref = NULL)
```

## Arguments

- path:

  (`string`) Path to a package.

- install_ref:

  (`string`) The `local::` reference requested in `pkg`, or `NULL` for
  the local package at `root`.

## Value

A list describing the root, with `kind = "local"`.
