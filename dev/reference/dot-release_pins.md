# Add held root pins for reached packages

Add held root pins for reached packages

## Usage

``` r
.release_pins(state, packages)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- packages:

  (`character`) Packages reached by a followed dependency.

## Value

`NULL`, invisibly; `state` is updated.
