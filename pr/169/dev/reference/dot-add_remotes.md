# Record the Remotes of a DESCRIPTION

Only `Remotes` (and `Config/Needs/*` references) for dependencies of
`types` count, except for roots (`is_local`), whose `Remotes` apply
anywhere in the tree. Gilead references to local packages are ignored.
Gilead `Remotes` of roots for other packages are held until a followed
dependency (or `pkg`) reaches that package (see
[`.release_pins()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-release_pins.md)),
but keep their place in the order found. Non-Gilead `Remotes` of roots
are filtered to needed packages when planning (see
[`.other_dep_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-other_dep_refs.md)).

## Usage

``` r
.add_remotes(state, desc, requested_by, types, is_local)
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

- types:

  (`character`) Dependency types to follow, such as `"Imports"` or
  `"Config/Needs/website"`.

- is_local:

  (`logical`) Whether the references were requested by the local
  package, by `pkg` itself, or by a package in `pkg`.

## Value

`NULL`, invisibly; `state` is updated.
