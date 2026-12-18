# Check whether a package is installed

Check whether a package is installed

## Usage

``` r
.is_pkg_installed(package, lib, min_version = NA)
```

## Arguments

- package:

  (`string`) Package name.

- lib:

  (`string`) Library to install packages into. Defaults to the first
  entry of [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

- min_version:

  (`string`) Minimum version, or `NA` for any version.

## Value

`TRUE` if the package is installed in `lib` or
[`.libPaths()`](https://rdrr.io/r/base/libPaths.html) (at `min_version`
or higher).
