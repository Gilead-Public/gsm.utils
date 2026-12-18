# Record the Remotes of a DESCRIPTION

Only `Remotes` for dependencies of `dep_types` count. Gilead references
to local packages are ignored. Gilead `Remotes` of roots (`is_local`)
for other packages are held until a followed dependency reaches that
package (see
[`.release_pins()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-release_pins.md)).

## Usage

``` r
.add_remotes(state, desc, requested_by, dep_types, is_local)
```

## Arguments

- state:

  (`environment`) Mutable state shared by a group of helpers.

- desc:

  (`list`) A parsed `DESCRIPTION` from
  [`.parse_description()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_description.md),
  or `NULL`.

- requested_by:

  (`string`) Label for who requested the references.

- dep_types:

  (`character`) Dependency types to follow for the roots, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

- is_local:

  (`logical`) Whether the references were requested by the local
  package, by `pkg` itself, or by a package in `pkg`.

## Value

`NULL`, invisibly; `state` is updated.
