# Record Gilead candidates

Record Gilead candidates

## Usage

``` r
.add_candidates(state, refs, requested_by, is_local)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- refs:

  (`data.frame`) Parsed references from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

- requested_by:

  (`string`) Label for who requested the references.

- is_local:

  (`logical`) Whether the references were requested by the local
  package, by `pkg` itself, or by a package in `pkg`.

## Value

`NULL`, invisibly; `state` is updated.
