# Shared parameters for `pkg()` helpers

Shared parameters for
[`pkg()`](https://gilead-public.github.io/gsm.utils/dev/reference/pkg.md)
helpers

## Arguments

- roots:

  (`list`) Roots from
  [`.local_root()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-local_root.md)
  or
  [`.build_pkg_roots()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-build_pkg_roots.md).

- dep_types:

  (`list`) Dependency types to follow, with `direct` (for the roots) and
  `indirect` (for their dependencies) elements, from
  [`.resolve_dep_types()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_dep_types.md).

- types:

  (`character`) Dependency types to follow, such as `"Imports"` or
  `"Config/Needs/website"`.

- tree:

  (`list`) Collected references from
  [`.collect_gilead_tree()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-collect_gilead_tree.md).

- resolved:

  (`data.frame`) Winning references from
  [`.resolve_gilead_winners()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-resolve_gilead_winners.md).

- refs:

  (`data.frame`) Parsed references from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

- ref:

  (`data.frame`) A single row from
  [`.parse_remote_refs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_remote_refs.md).

- owner:

  (`string`) GitHub repository owner.

- repo:

  (`string`) GitHub repository name.

- desc:

  (`list`) A parsed `DESCRIPTION` from
  [`.parse_description()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-parse_description.md),
  or `NULL`.

- descs:

  (`list`) Parsed `DESCRIPTION`s of winning references, named by
  package.

- state:

  (`environment`) Mutable state shared by a group of helpers.

- requested_by:

  (`string`) Label for who requested the references.

- is_local:

  (`logical`) Whether the references were requested by the local
  package, by `pkg` itself, or by a package in `pkg`.

- failed:

  (`character`) References whose `DESCRIPTION` couldn't be fetched.

- plan:

  (`list`) An installation plan from
  [`.plan_installs()`](https://gilead-public.github.io/gsm.utils/dev/reference/dot-plan_installs.md).

- installed:

  (`data.frame`) Installed Gilead packages, as returned by
  [`pkg()`](https://gilead-public.github.io/gsm.utils/dev/reference/pkg.md).
