# Replace missing references with the default branch

References without `@` or `#` are rewritten to use the repository's
default branch, typed as `"dev"` when that branch is `dev` and `"main"`
otherwise. References whose default branch can't be found are left
unchanged (and rank with `"dev"`; see
[`.gilead_ref_tier()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-gilead_ref_tier.md)).

## Usage

``` r
.normalize_default_refs(refs)
```

## Arguments

- refs:

  (`data.frame`) Parsed references from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

## Value

`refs`, with default references normalized.
