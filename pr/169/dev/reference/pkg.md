# Install packages with Gilead-aware dependency resolution

A drop-in replacement for
[`pak::pak()`](https://pak.r-lib.org/reference/pak.html) that resolves
conflicting versions of Gilead packages (packages referenced as
`Gilead-Public/*` or `Gilead-BioStats/*` GitHub remotes). The gsm
packages are tightly interconnected, and their `Remotes` often request
different versions of the same package, which causes
[`pak::pak()`](https://pak.r-lib.org/reference/pak.html) to fail.
`pkg()` collects every such request, picks a single "winner" per
package, and installs the winners.

## Usage

``` r
pkg(
  pkg = NULL,
  lib = NULL,
  upgrade = NULL,
  ask = rlang::is_interactive(),
  dependencies = NULL,
  root = "."
)
```

## Arguments

- pkg:

  (`character`) Package references to install, using the same syntax as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html).
  If `NULL` (default), installs the development dependencies of the
  local package at `root`, like
  [`pak::local_install_dev_deps()`](https://pak.r-lib.org/reference/local_install_dev_deps.html).

- lib:

  (`string`) Library to install packages into. Defaults to the first
  entry of [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

- upgrade:

  (`boolean`) Whether to upgrade non-Gilead packages to their latest
  available versions. Defaults to `TRUE` when `pkg` is `NULL` and
  `FALSE` otherwise, matching
  [`pak::pak()`](https://pak.r-lib.org/reference/pak.html). Winning
  Gilead references are always installed at their current commit.

- ask:

  (`boolean`) Whether to list what will be installed and ask for
  confirmation in the console before installing anything.

- dependencies:

  Dependency types to install for the local package or the packages in
  `pkg`. Accepts the same values as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html)
  (see [dependency
  types](https://pak.r-lib.org/reference/package-dependency-types.html)):
  `NA` (hard dependencies), `TRUE` (hard dependencies plus `Suggests`),
  `FALSE`, a character vector of dependency types (such as
  `c("hard", "Config/Needs/website")`), or a list with `direct` and
  `indirect` dependency types. Defaults to `TRUE` when `pkg` is `NULL`
  and `NA` otherwise. Unless you use a list, indirect dependencies are
  hard dependencies.

- root:

  (`string`) Path to the local package. Only used when `pkg` is `NULL`.
  Default is `"."`.

## Value

Invisibly returns a data frame with one row per Gilead package, with
columns `package`, `ref` (the installed reference), `requested_by`,
`conflict`, `alternatives` (other requested references), and `status`
(pak's library status: `"new"`, `"update"`, or `"current"` if the
package was already up to date). Has zero rows if the user cancels.

## Details

### Choosing a winner

`pkg()` follows `Remotes` through every Gilead package in the dependency
tree. When more than one reference is requested for the same package,
the highest-ranked one wins:

1.  A pull request (`#123`) or specific `@` reference (other than
    `@dev`, `@main`, or `@*release`) requested by the local package or
    by `pkg`.

2.  Any other pull request reference.

3.  Any other specific `@` reference.

4.  `@dev`.

5.  `@main` or `@*release`, whichever has the most recent commit.

A reference without `@` or `#` means the repository's default branch, so
it ranks as `@dev` or `@main`. If references tie, `pkg()` picks one (the
highest-numbered pull request, or the first reference found) and warns
about the conflict.

`Remotes` of the local package (or of packages in `pkg`) also apply to
Gilead packages that are only indirect dependencies, so you can pin any
package in the tree.

The local package is never installed from a remote reference. If a
Gilead dependency needs the local package and it isn't installed (or is
too old), the local copy is installed.

### Messages

At the end, `pkg()` reports which reference was installed for each
Gilead package and, when there was a conflict, which others were
requested. If an installation fails, the error says which Gilead
packages were and weren't installed.

### GitHub access

`pkg()` reads `DESCRIPTION` files from GitHub with the gh package. Set
the `GITHUB_PAT` environment variable (or configure gitcreds) to access
private repositories and avoid rate limits. `pkg()` also needs the pak
package.

## Examples

``` r
if (FALSE) { # \dontrun{
# In a gsm package checkout: install dev deps with Gilead-aware resolution
pkg()

# Install a specific package (and resolve its Gilead deps)
pkg("Gilead-Public/gsm.core@dev")
} # }
```
