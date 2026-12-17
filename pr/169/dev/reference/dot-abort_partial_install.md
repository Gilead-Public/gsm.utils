# Abort after a failed installation

Abort after a failed installation

## Usage

``` r
.abort_partial_install(refs, i, parent)
```

## Arguments

- refs:

  (`character`) References in the installation plan.

- i:

  (`integer`) Index of the reference that failed.

- parent:

  (`condition`) The error from pak.

## Value

Nothing; always errors.
