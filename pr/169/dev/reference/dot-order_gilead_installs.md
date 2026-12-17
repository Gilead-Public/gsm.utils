# Order packages so dependencies are installed first

Order packages so dependencies are installed first

## Usage

``` r
.order_gilead_installs(packages, deps)
```

## Arguments

- packages:

  (`character`) Packages to order.

- deps:

  (`list`) Named list of dependencies for each package.

## Value

A character vector of `packages`, dependencies first. Packages in
dependency cycles keep their original relative order at the end.
