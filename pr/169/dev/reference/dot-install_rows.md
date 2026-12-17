# Build the table of packages to install without dependencies

Build the table of packages to install without dependencies

## Usage

``` r
.install_rows(gilead, local_installs, descs, resolved, needed_by)
```

## Arguments

- gilead:

  (`character`) Needed Gilead packages.

- local_installs:

  (`list`) Local roots from
  [`.local_installs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-local_installs.md).

- descs:

  (`list`) Parsed `DESCRIPTION`s of winning references, named by
  package.

- resolved:

  (`data.frame`) Winning references from
  [`.resolve_gilead_winners()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_gilead_winners.md).

- needed_by:

  (`list`) Gilead packages that need each local package, from
  [`.collect_needs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-collect_needs.md).

## Value

A data frame with columns `package`, `ref`, `kind` (`"gilead"` or
`"local"`), and `needed_by` (for local packages), in installation order.
