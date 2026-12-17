# Check whether a package is installed

Check whether a package is installed

## Usage

``` r
.is_pkg_installed(package, lib)
```

## Arguments

- package:

  (`string`) Package name.

- lib:

  (`string`) Library to install packages into. Defaults to the first
  entry of [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

## Value

`TRUE` if the package is installed in `lib` or
[`.libPaths()`](https://rdrr.io/r/base/libPaths.html).
