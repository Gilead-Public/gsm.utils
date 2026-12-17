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

  (`boolean`) Whether to ask for confirmation before installing.

- dependencies:

  Dependency types to install for the local package or the packages in
  `pkg`. Accepts the same values as
  [`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html):
  `NA` (hard dependencies), `TRUE` (hard dependencies plus `Suggests`),
  `FALSE`, or a character vector of dependency types. Defaults to `TRUE`
  when `pkg` is `NULL` and `NA` otherwise. Indirect dependencies are
  always hard dependencies.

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

### Collecting references

Starting from the local package (when `pkg` is `NULL`) or the requested
packages, `pkg()` reads the `Remotes` field of each `DESCRIPTION` and
recursively fetches the `DESCRIPTION` of every referenced Gilead package
from GitHub. As in
[`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html),
a `Remotes` entry is only considered when the package that lists it
depends on the referenced package according to `dependencies`.

The local package (or any `local::` package in `pkg`) is never installed
from a remote reference, even if another package's `Remotes` requests
it.

GitHub is accessed with the gh package, so set the `GITHUB_PAT`
environment variable (or configure gitcreds) to access private
repositories and to avoid rate limits. `pkg()` requires the gh and pak
packages, which are suggested (not imported) by gsm.utils.

### Choosing a winner

For each Gilead package, references are ranked (highest first):

1.  A pull request (`#123`) or specific `@` reference (other than
    `@dev`, `@main`, or `@*release`) requested by the local package's
    `DESCRIPTION` (or by `pkg` itself, or the `DESCRIPTION` of a package
    in `pkg`). This always wins.

2.  A pull request (`#123`) reference.

3.  A specific `@` reference other than `@dev`, `@main`, or `@*release`.

4.  `@dev`.

5.  `@main` or `@*release`. These are treated as equivalent; when they
    differ, the reference with the most recent commit wins.

A reference without `@` or `#` (such as `Gilead-Public/gsm.core`) points
at the repository's default branch, which is looked up on GitHub. It is
treated as `@dev` when the default branch is `dev` (so
`Gilead-Public/gsm.core` and `Gilead-Public/gsm.core@dev` don't
conflict), and as `@main` otherwise. If the default branch can't be
found, the reference ranks with `@dev`.

When different references tie in tiers 1 through 4, the highest-numbered
pull request wins if all are pull requests, and otherwise the first
reference found wins. A warning describes the conflict. References whose
`DESCRIPTION` can't be fetched only win if no alternative is available.

### Installation

Non-Gilead dependencies are installed with a single call to
[`pak::pkg_install()`](https://pak.r-lib.org/reference/pkg_install.html),
using `Remotes` from the local package and the winning Gilead references
only. Plain package references (including non-Gilead packages in `pkg`)
get the highest minimum (`>=`) version required by the dependencies that
are installed (as `<package>@>=<version>`). Each winning Gilead
reference is then installed with `dependencies = FALSE` in dependency
order (so its own pinned Gilead references don't override the winners).
Packages in `pkg` with `local::` references are installed the same way,
in dependency order.

When `pkg` is `NULL` and a Gilead dependency hard-depends on the local
package (a circular dependency, such as a package that `Suggests` a
Gilead package that `Imports` it), the local package is not installed
unless it must be: if no version of it is installed, the local copy at
`root` is installed with `dependencies = FALSE` before the packages that
need it.

A message at the end summarizes which reference was installed for each
Gilead package (or whether it was already up to date), and which other
references were requested when there was a conflict. If installing a
Gilead or `local::` package fails, `pkg()` stops and reports which of
those packages were already installed.

## Examples

``` r
if (FALSE) { # \dontrun{
# In a gsm package checkout: install dev deps with Gilead-aware resolution
pkg()

# Install a specific package (and resolve its Gilead deps)
pkg("Gilead-Public/gsm.core@dev")
} # }
```
