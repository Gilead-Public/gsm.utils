# Rank Gilead references

Rank Gilead references

## Usage

``` r
.gilead_ref_tier(type, is_local)
```

## Arguments

- type:

  (`character`) Reference types from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

- is_local:

  (`logical`) Whether the references were requested by the local
  package, by `pkg` itself, or by a package in `pkg`.

## Value

An integer vector of tiers; lower is better.
