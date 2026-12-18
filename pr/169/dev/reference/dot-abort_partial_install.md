# Abort after a failed installation

Abort after a failed installation

## Usage

``` r
.abort_partial_install(refs, i, parent)
```

## Arguments

- refs:

  (`character`) Gilead and local references in the installation plan.

- i:

  (`integer`) Index of the reference that failed, or `0` if installing
  non-Gilead packages failed.

- parent:

  (`condition`) The error from pak.

## Value

Nothing; always errors.
