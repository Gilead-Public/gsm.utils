# Install one package without dependencies

pak's messages are suppressed; errors and warnings still surface.

## Usage

``` r
.install_without_deps(install, lib)
```

## Arguments

- install:

  (`data.frame`) A single row from
  [`.install_rows()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-install_rows.md).

- lib:

  (`string`) Library to install packages into. Defaults to the first
  entry of [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

## Value

pak's `lib_status` for the package (such as `"new"`, `"update"`, or
`"current"`), or `NA` if pak doesn't report it.
