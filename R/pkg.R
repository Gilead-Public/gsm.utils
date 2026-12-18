#' Install packages with Gilead-aware dependency resolution
#'
#' A drop-in replacement for [pak::pak()] that resolves conflicting versions of
#' Gilead packages (packages referenced as `Gilead-Public/*` or
#' `Gilead-BioStats/*` GitHub remotes). The gsm packages are tightly
#' interconnected, and their `Remotes` often request different versions of the
#' same package, which causes [pak::pak()] to fail. `pkg()` collects every such
#' request, picks a single "winner" per package, and installs the winners.
#'
#' @details
#'
#' ## Choosing a winner
#'
#' `pkg()` follows `Remotes` through every Gilead package in the dependency
#' tree. When more than one reference is requested for the same package, the
#' highest-ranked one wins:
#'
#' 1. A pull request (`#123`) or specific `@` reference (other than `@dev`,
#'    `@main`, or `@*release`) requested by the local package or by `pkg`.
#' 2. Any other pull request reference.
#' 3. Any other specific `@` reference.
#' 4. `@dev`.
#' 5. `@main` or `@*release`, whichever has the most recent commit.
#'
#' A reference without `@` or `#` means the repository's default branch, so it
#' ranks as `@dev` or `@main`. If references tie, `pkg()` picks one (the
#' highest-numbered pull request, or the first reference found) and warns about
#' the conflict.
#'
#' `Remotes` of the local package (or of packages in `pkg`) also apply to
#' packages that are only indirect dependencies, so you can pin any package in
#' the tree.
#'
#' The local package is never installed from a remote reference. If a Gilead
#' dependency needs the local package and it isn't installed (or is too old),
#' the local copy is installed.
#'
#' ## Messages
#'
#' At the end, `pkg()` reports which reference was installed for each Gilead
#' package and, when there was a conflict, which others were requested. If an
#' installation fails, the error says which Gilead packages were and weren't
#' installed.
#'
#' ## GitHub access
#'
#' `pkg()` reads `DESCRIPTION` files from GitHub with the gh package. Set the
#' `GITHUB_PAT` environment variable (or configure gitcreds) to access private
#' repositories and avoid rate limits. `pkg()` also needs the pak package.
#'
#' @param pkg (`character`) Package references to install, using the same syntax
#'   as [pak::pkg_install()]. If `NULL` (default), installs the development
#'   dependencies of the local package at `root`, like
#'   [pak::local_install_dev_deps()].
#' @param lib (`string`) Library to install packages into. Defaults to the first
#'   entry of [.libPaths()].
#' @param upgrade (`boolean`) Whether to upgrade non-Gilead packages to their
#'   latest available versions. Defaults to `TRUE` when `pkg` is `NULL` and
#'   `FALSE` otherwise, matching [pak::pak()]. Winning Gilead references are
#'   always installed at their current commit.
#' @param ask (`boolean`) Whether to list what will be installed and ask for
#'   confirmation in the console before installing anything.
#' @param dependencies Dependency types to install for the local package or the
#'   packages in `pkg`. Accepts the same values as [pak::pkg_install()] (see
#'   [dependency
#'   types](https://pak.r-lib.org/reference/package-dependency-types.html)):
#'   `NA` (hard dependencies), `TRUE` (hard dependencies plus `Suggests`),
#'   `FALSE`, a character vector of dependency types (such as
#'   `c("hard", "Config/Needs/website")`), or a list with `direct` and
#'   `indirect` dependency types. Defaults to `TRUE` when `pkg` is `NULL` and
#'   `NA` otherwise. Unless you use a list, indirect dependencies are hard
#'   dependencies.
#' @param root (`string`) Path to the local package. Only used when `pkg` is
#'   `NULL`. Default is `"."`.
#'
#' @return Invisibly returns a data frame with one row per Gilead package, with
#'   columns `package`, `ref` (the installed reference), `requested_by`,
#'   `conflict`, `alternatives` (other requested references), and `status`
#'   (pak's library status: `"new"`, `"update"`, or `"current"` if the package
#'   was already up to date). Has zero rows if the user cancels.
#' @export
#'
#' @examples
#' \dontrun{
#' # In a gsm package checkout: install dev deps with Gilead-aware resolution
#' pkg()
#'
#' # Install a specific package (and resolve its Gilead deps)
#' pkg("Gilead-Public/gsm.core@dev")
#' }
pkg <- function(
  pkg = NULL,
  lib = NULL,
  upgrade = NULL,
  ask = rlang::is_interactive(),
  dependencies = NULL,
  root = "."
) {
  rlang::check_installed(c("gh", "pak"), reason = "to use `pkg()`.")
  local_mode <- is.null(pkg)
  lib <- lib %||% .libPaths()[[1L]]
  upgrade <- upgrade %||% local_mode
  dependencies <- dependencies %||% if (local_mode) TRUE else NA
  dep_types <- .resolve_dep_types(dependencies)
  roots <- if (local_mode) {
    list(.local_root(root))
  } else {
    .build_pkg_roots(pkg, dep_types)
  }

  installed <- .install_pkg_dependencies(
    roots,
    lib,
    upgrade,
    ask,
    dependencies,
    dep_types
  )
  .inform_gilead_resolution(installed)
  invisible(installed)
}

#' Shared parameters for `pkg()` helpers
#'
#' @param roots (`list`) Roots from [.local_root()] or [.build_pkg_roots()].
#' @param dep_types (`list`) Dependency types to follow, with `direct` (for the
#'   roots) and `indirect` (for their dependencies) elements, from
#'   [.resolve_dep_types()].
#' @param types (`character`) Dependency types to follow, such as
#'   `"Imports"` or `"Config/Needs/website"`.
#' @param tree (`list`) Collected references from [.collect_gilead_tree()].
#' @param resolved (`data.frame`) Winning references from
#'   [.resolve_gilead_winners()].
#' @param refs (`data.frame`) Parsed references from [.parse_remote_refs()].
#' @param ref (`data.frame`) A single row from [.parse_remote_refs()].
#' @param owner (`string`) GitHub repository owner.
#' @param repo (`string`) GitHub repository name.
#' @param desc (`list`) A parsed `DESCRIPTION` from [.parse_description()], or
#'   `NULL`.
#' @param descs (`list`) Parsed `DESCRIPTION`s of winning references, named by
#'   package.
#' @param state (`environment`) Mutable state shared by a group of helpers.
#' @param requested_by (`string`) Label for who requested the references.
#' @param is_local (`logical`) Whether the references were requested by the
#'   local package, by `pkg` itself, or by a package in `pkg`.
#' @param failed (`character`) References whose `DESCRIPTION` couldn't be
#'   fetched.
#' @param plan (`list`) An installation plan from [.plan_installs()].
#' @param installed (`data.frame`) Installed Gilead packages, as returned by
#'   [pkg()].
#'
#' @name .pkg-params
#' @keywords internal
NULL

#' Resolve and install dependencies for `pkg()`
#'
#' @inheritParams .pkg-params
#' @inheritParams pkg
#' @returns A data frame of Gilead packages (see [pkg()]), with zero rows if
#'   the user cancels.
#' @keywords internal
.install_pkg_dependencies <- function(
  roots,
  lib,
  upgrade,
  ask,
  dependencies,
  dep_types
) {
  tree <- .collect_gilead_tree(roots, dep_types)
  resolved <- .resolve_gilead_winners(tree$candidates, tree$failed)
  plan <- .plan_installs(roots, tree, resolved, dep_types, lib)
  status <- .run_install_plan(plan, lib, upgrade, ask, dependencies)
  packages <- if (is.null(status)) character() else plan$gilead
  cols <- c("package", "ref", "requested_by", "conflict", "alternatives")
  installed <- resolved[match(packages, resolved$package), cols, drop = FALSE]
  installed$status <- as.character(status[packages])
  rownames(installed) <- NULL
  installed
}

# Reference parsing ------------------------------------------------------------

#' GitHub organizations that host Gilead packages
#'
#' @keywords internal
.gilead_orgs <- c("gilead-public", "gilead-biostats")

#' Hard dependency types
#'
#' @keywords internal
.hard_dep_types <- c("Depends", "Imports", "LinkingTo")

#' Packages that ship with R
#'
#' @keywords internal
.base_packages <- c(
  "R",
  "base",
  "compiler",
  "datasets",
  "graphics",
  "grDevices",
  "grid",
  "methods",
  "parallel",
  "splines",
  "stats",
  "stats4",
  "tcltk",
  "tools",
  "utils"
)

#' Parse package references
#'
#' @param x (`character`) Package references in pak syntax.
#' @returns A data frame with one row per reference.
#' @keywords internal
.parse_remote_refs <- function(x) {
  x <- trimws(as.character(x))
  parts <- .match_github_refs(x)
  package <- .ref_package(x, parts)
  ref <- .ref_string(x, parts)
  data.frame(
    input = x,
    package = package,
    owner = parts$owner,
    repo = parts$repo,
    subdir = parts$subdir,
    type = .ref_type(parts),
    value = parts$value,
    ref = ref,
    install_ref = ifelse(
      parts$github & package != parts$repo,
      paste0(package, "=", ref),
      ref
    ),
    github = parts$github,
    gilead = parts$github & tolower(parts$owner) %in% .gilead_orgs,
    stringsAsFactors = FALSE
  )
}

#' Split GitHub references into their parts
#'
#' @inheritParams .parse_remote_refs
#' @returns A data frame with columns `name`, `owner`, `repo`, `subdir`, `sep`,
#'   `value` (empty strings for non-GitHub references), and `github`.
#' @keywords internal
.match_github_refs <- function(x) {
  pattern <- paste0(
    "^(?:([A-Za-z][A-Za-z0-9.]*)=)?(?:github::)?",
    "([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)(/[^@#]+)?(?:([@#])(.+))?$"
  )
  matches <- regmatches(x, regexec(pattern, x, perl = TRUE))
  fields <- c("name", "owner", "repo", "subdir", "sep", "value")
  parts <- purrr::map(matches, function(m) {
    if (length(m)) m[-1] else rep("", length(fields))
  })
  parts <- as.data.frame(
    matrix(
      as.character(unlist(parts)),
      ncol = length(fields),
      byrow = TRUE,
      dimnames = list(NULL, fields)
    ),
    stringsAsFactors = FALSE
  )
  parts$subdir <- sub("^/", "", sub("/$", "", parts$subdir))
  parts$github <- lengths(matches) > 0
  parts
}

#' Find the package name of each reference
#'
#' For non-GitHub references without a `<package>=` prefix, the name is
#' inferred from the last component of the reference, as pak does for git
#' remotes (see [.guess_ref_package()]).
#'
#' @inheritParams .parse_remote_refs
#' @param parts (`data.frame`) Reference parts from [.match_github_refs()].
#' @returns A character vector of package names (`NA` when unknown).
#' @keywords internal
.ref_package <- function(x, parts) {
  non_github <- ifelse(
    grepl("^[A-Za-z][A-Za-z0-9.]*=", x),
    sub("=.*$", "", x),
    .guess_ref_package(x)
  )
  ifelse(
    parts$github,
    ifelse(nzchar(parts$name), parts$name, parts$repo),
    non_github
  )
}

#' Guess the package name of a non-GitHub reference
#'
#' @inheritParams .parse_remote_refs
#' @returns A character vector of package names (`NA` when the guess isn't a
#'   valid package name).
#' @keywords internal
.guess_ref_package <- function(x) {
  path <- sub("^[A-Za-z]+::", "", x)
  has_scheme <- grepl("^[A-Za-z][A-Za-z0-9+.-]*://", path)
  path <- sub("^[A-Za-z][A-Za-z0-9+.-]*://", "", path)
  is_ssh <- grepl("^[^/@]+@[^/:@]+:", path)
  path <- ifelse(has_scheme | is_ssh, sub("^[^/@]*@", "", path), path)
  path <- sub("[@#].*$", "", path)
  name <- basename(sub("/+$", "", path))
  name <- sub("\\.git$", "", name)
  name <- sub("(_[^_]*)?\\.(tar\\.gz|tgz|zip)$", "", name)
  ifelse(grepl("^[A-Za-z][A-Za-z0-9.]*$", name), name, NA_character_)
}

#' Build canonical reference strings
#'
#' @inheritParams .ref_package
#' @returns A character vector of references without package names or a
#'   `github::` prefix.
#' @keywords internal
.ref_string <- function(x, parts) {
  ifelse(
    parts$github,
    paste0(
      parts$owner,
      "/",
      parts$repo,
      ifelse(nzchar(parts$subdir), "/", ""),
      parts$subdir,
      parts$sep,
      parts$value
    ),
    x
  )
}

#' Classify references
#'
#' @inheritParams .ref_package
#' @returns A character vector of types: `"pr"`, `"dev"`, `"main"`,
#'   `"release"`, `"ref"`, `"default"` (no reference), or `NA` (not GitHub).
#' @keywords internal
.ref_type <- function(parts) {
  dplyr::case_when(
    !parts$github ~ NA_character_,
    parts$sep == "#" ~ "pr",
    parts$sep == "@" & parts$value == "dev" ~ "dev",
    parts$sep == "@" & parts$value == "main" ~ "main",
    parts$sep == "@" & parts$value == "*release" ~ "release",
    parts$sep == "@" ~ "ref",
    .default = "default"
  )
}

#' Rank Gilead references
#'
#' @param type (`character`) Reference types from [.parse_remote_refs()].
#' @inheritParams .pkg-params
#' @returns An integer vector of tiers; lower is better.
#' @keywords internal
.gilead_ref_tier <- function(type, is_local) {
  dplyr::case_when(
    is_local & type %in% c("pr", "ref") ~ 1L,
    type == "pr" ~ 2L,
    type == "ref" ~ 3L,
    type %in% c("dev", "default") ~ 4L,
    .default = 5L
  )
}

#' Replace missing references with the default branch
#'
#' References without `@` or `#` are rewritten to use the repository's default
#' branch, typed as `"dev"` when that branch is `dev` and `"main"` otherwise.
#' References whose default branch can't be found are left unchanged (and rank
#' with `"dev"`; see [.gilead_ref_tier()]).
#'
#' @inheritParams .pkg-params
#' @returns `refs`, with default references normalized.
#' @keywords internal
.normalize_default_refs <- function(refs) {
  for (i in which(refs$type == "default")) {
    branch <- .default_branch(refs$owner[[i]], refs$repo[[i]])
    if (!is.na(branch)) {
      refs[i, ] <- .branch_ref(refs[i, , drop = FALSE], branch)
    }
  }
  refs
}

#' Point a reference at a branch
#'
#' @inheritParams .pkg-params
#' @param branch (`string`) The repository's default branch.
#' @returns A one-row data frame like `ref`.
#' @keywords internal
.branch_ref <- function(ref, branch) {
  out <- .parse_remote_refs(paste0(ref$install_ref, "@", branch))
  out$type <- if (branch == "dev") "dev" else "main"
  out
}

# DESCRIPTION handling ---------------------------------------------------------

#' Parse DESCRIPTION contents
#'
#' @param dcf (`matrix`) A matrix as returned by [read.dcf()].
#' @returns A list with `package`, `deps` (a data frame with `package`, `type`,
#'   and `version` columns; see [.parse_dep_field()]), `remotes` (a character
#'   vector), and `needs` (references in `Config/Needs/*` fields; see
#'   [.parse_needs_field()]).
#' @keywords internal
.parse_description <- function(dcf) {
  dep_types <- c(.hard_dep_types, "Suggests", "Enhances")
  deps <- purrr::map(dep_types, function(type) {
    .parse_dep_field(.dcf_field(dcf, type), type)
  })
  needs_types <- grep("^Config/Needs/", colnames(dcf), value = TRUE)
  needs <- .bind_or_empty(
    purrr::map(needs_types, function(type) {
      .parse_needs_field(.dcf_field(dcf, type), type)
    }),
    .parse_needs_field(NA, character())
  )
  list(
    package = unname(.dcf_field(dcf, "Package")),
    deps = rbind(do.call(rbind, deps), needs[names(deps[[1]])]),
    remotes = .split_dep_field(.dcf_field(dcf, "Remotes")),
    needs = needs
  )
}

#' Parse a `Config/Needs/*` field
#'
#' These fields list package references, which pak follows only when their
#' type is requested in `dependencies`.
#'
#' @inheritParams .parse_dep_field
#' @returns A data frame with the columns of [.parse_dep_field()] plus `ref`
#'   (the reference). `package` is the reference itself if the package name
#'   can't be found.
#' @keywords internal
.parse_needs_field <- function(x, type) {
  refs <- .split_dep_field(x)
  package <- .parse_remote_refs(refs)$package
  data.frame(
    package = ifelse(is.na(package), refs, package),
    type = rep(type, length(refs)),
    version = rep(NA_character_, length(refs)),
    ref = refs,
    stringsAsFactors = FALSE
  )
}

#' Parse a DESCRIPTION dependency field
#'
#' @inheritParams .split_dep_field
#' @param type (`string`) Dependency type, such as `"Imports"`.
#' @returns A data frame with columns `package`, `type`, and `version` (the
#'   minimum version from a `>=` requirement, or `NA`), excluding `R`.
#' @keywords internal
.parse_dep_field <- function(x, type) {
  parts <- .split_dep_field(x)
  package <- trimws(sub("\\(.*$", "", parts))
  version <- ifelse(
    grepl("\\(\\s*>=", parts),
    sub("^.*>=\\s*([^) ]+).*$", "\\1", parts),
    NA_character_
  )
  keep <- nzchar(package) & package != "R" & !duplicated(package)
  data.frame(
    package = package[keep],
    type = rep(type, sum(keep)),
    version = version[keep],
    stringsAsFactors = FALSE
  )
}

#' Read a DESCRIPTION field
#'
#' @inheritParams .parse_description
#' @param name (`string`) Field name.
#' @returns The field value, or `NA` if it's missing.
#' @keywords internal
.dcf_field <- function(dcf, name) {
  if (name %in% colnames(dcf)) dcf[1, name] else NA_character_
}

#' Parse DESCRIPTION text
#'
#' @param txt (`string`) Contents of a `DESCRIPTION` file.
#' @returns A parsed `DESCRIPTION` (see [.parse_description()]).
#' @keywords internal
.parse_description_text <- function(txt) {
  con <- textConnection(txt)
  on.exit(close(con))
  .parse_description(read.dcf(con))
}

#' Split a comma-separated DESCRIPTION field
#'
#' @param x (`string`) Field value, or `NA`.
#' @returns A character vector of unique, non-empty entries.
#' @keywords internal
.split_dep_field <- function(x) {
  if (length(x) == 0 || is.na(x)) {
    return(character())
  }
  parts <- trimws(strsplit(x, ",", fixed = TRUE)[[1]])
  unique(parts[nzchar(parts)])
}

#' List dependencies of the given types
#'
#' @inheritParams .pkg-params
#' @returns A character vector of package names.
#' @keywords internal
.desc_deps <- function(desc, types) {
  unique(.dep_rows(desc, types)$package)
}

#' Select dependency rows of the given types
#'
#' @inheritParams .pkg-params
#' @returns The rows of `desc$deps` (see [.parse_dep_field()]) of `types`.
#' @keywords internal
.dep_rows <- function(desc, types) {
  if (is.null(desc)) {
    return(.parse_dep_field(NA, character()))
  }
  desc$deps[desc$deps$type %in% types, , drop = FALSE]
}

#' List package references from `Config/Needs/*` fields
#'
#' @inheritParams .pkg-params
#' @returns A character vector of references of `types` that are more than a
#'   package name (such as `r-lib/pkgdown`).
#' @keywords internal
.needs_refs <- function(desc, types) {
  needs <- desc$needs
  needs$ref[needs$type %in% types & needs$ref != needs$package]
}

#' Convert pak's `dependencies` argument to dependency types
#'
#' Mirrors pak's interpretation (see
#' <https://pak.r-lib.org/reference/package-dependency-types.html>).
#'
#' @inheritParams pkg
#' @returns A list with `direct` and `indirect` dependency types (character
#'   vectors).
#' @keywords internal
.resolve_dep_types <- function(dependencies) {
  types <- if (isTRUE(dependencies)) {
    list(c(.hard_dep_types, "Suggests"), .hard_dep_types)
  } else if (isFALSE(dependencies)) {
    list(character(), character())
  } else if (is.list(dependencies)) {
    if (!identical(names(dependencies), c("direct", "indirect"))) {
      cli::cli_abort(
        "A list {.arg dependencies} must have names {.val direct} and
        {.val indirect}.",
        class = "gsm.utils-error-pkg_dependencies"
      )
    }
    dependencies
  } else if (length(dependencies) == 1 && is.na(dependencies)) {
    list(.hard_dep_types, .hard_dep_types)
  } else {
    list(dependencies, .hard_dep_types)
  }
  purrr::set_names(
    purrr::map(types, .expand_dep_types),
    c("direct", "indirect")
  )
}

#' Expand dependency type shortcuts
#'
#' @param x (`character`) Dependency types, possibly including `"hard"`,
#'   `"soft"`, or `"all"`.
#' @returns A character vector of dependency types.
#' @keywords internal
.expand_dep_types <- function(x) {
  x <- as.character(x)
  shortcuts <- c("hard", "soft", "all")
  unique(c(
    if (any(x %in% shortcuts)) .hard_dep_types,
    if (any(x %in% c("soft", "all"))) c("Suggests", "Enhances"),
    x[!x %in% shortcuts]
  ))
}

#' Read a local DESCRIPTION
#'
#' @param path (`string`) Path to a package.
#' @returns A parsed `DESCRIPTION` (see [.parse_description()]).
#' @keywords internal
.read_local_description <- function(path) {
  desc_path <- fs::path(path, "DESCRIPTION")
  if (!fs::file_exists(desc_path)) {
    cli::cli_abort("Can't find a {.file DESCRIPTION} file in {.path {path}}.")
  }
  .parse_description(read.dcf(desc_path))
}

# Roots ------------------------------------------------------------------------

#' Build a root for a local package
#'
#' @inheritParams .read_local_description
#' @param install_ref (`string`) The `local::` reference requested in `pkg`, or
#'   `NULL` for the local package at `root`.
#' @returns A list describing the root, with `kind = "local"`.
#' @keywords internal
.local_root <- function(path, install_ref = NULL) {
  desc <- .read_local_description(path)
  list(
    kind = "local",
    package = desc$package,
    path = path,
    desc = desc,
    install_ref = install_ref,
    label = paste0(desc$package, " (local)")
  )
}

#' Build roots for requested packages
#'
#' `local::` packages only count as `"local"` roots if their `Remotes` (or
#' `Config/Needs/*` references of the requested `dep_types`) include a Gilead
#' reference; otherwise they're `"other"` roots, like non-Gilead packages.
#'
#' @inheritParams pkg
#' @inheritParams .pkg-params
#' @returns A list of roots with `kind` `"local"`, `"gilead"`, or `"other"`.
#' @keywords internal
.build_pkg_roots <- function(pkg, dep_types) {
  purrr::map(pkg, function(ref) {
    if (startsWith(ref, "local::")) {
      root <- .local_root(sub("^local::", "", ref), install_ref = ref)
      refs <- c(
        root$desc$remotes,
        .needs_refs(root$desc, dep_types$direct)
      )
      if (any(.parse_remote_refs(refs)$gilead)) {
        return(root)
      }
      return(list(kind = "other", package = root$package, install_ref = ref))
    }
    parsed <- .parse_remote_refs(ref)
    if (parsed$gilead) {
      return(list(
        kind = "gilead",
        package = parsed$package,
        ref = .normalize_default_refs(parsed),
        label = "pkg() request"
      ))
    }
    list(kind = "other", package = parsed$package, install_ref = ref)
  })
}

#' Extract a field from roots of one kind
#'
#' @inheritParams .pkg-params
#' @param kind (`string`) Root kind.
#' @param field (`string`) Field to extract.
#' @returns A character vector.
#' @keywords internal
.roots_field <- function(roots, kind, field = "package") {
  roots <- purrr::keep(roots, function(root) root$kind == kind)
  as.character(unlist(purrr::map(roots, field)))
}

# GitHub access ----------------------------------------------------------------

#' Call the GitHub API
#'
#' @param endpoint (`string`) GitHub API endpoint.
#' @param ... Passed to [gh::gh()].
#' @returns The parsed response.
#' @keywords internal
.gh_get <- function(endpoint, ...) {
  gh::gh(endpoint, ...)
}

#' Find the latest release tag of a repository
#'
#' @inheritParams .pkg-params
#' @returns The tag name.
#' @keywords internal
.latest_release_tag <- function(owner, repo) {
  .gh_get(paste0("/repos/", owner, "/", repo, "/releases/latest"))$tag_name
}

#' Find the default branch of a repository
#'
#' @inheritParams .pkg-params
#' @returns The branch name, or `NA` if it can't be determined.
#' @keywords internal
.default_branch <- function(owner, repo) {
  tryCatch(
    .gh_get(paste0("/repos/", owner, "/", repo))$default_branch %||%
      NA_character_,
    error = function(e) NA_character_
  )
}

#' Fetch the DESCRIPTION of a GitHub reference
#'
#' @inheritParams .pkg-params
#' @returns A parsed `DESCRIPTION` (see [.parse_description()]).
#' @keywords internal
.fetch_gilead_description <- function(ref) {
  path <- if (nzchar(ref$subdir)) {
    paste0(ref$subdir, "/DESCRIPTION")
  } else {
    "DESCRIPTION"
  }
  git_ref <- switch(
    ref$type,
    pr = paste0("refs/pull/", ref$value, "/head"),
    release = .latest_release_tag(ref$owner, ref$repo),
    default = NULL,
    ref$value
  )
  endpoint <- paste0("/repos/", ref$owner, "/", ref$repo, "/contents/", path)
  res <- if (is.null(git_ref)) {
    .gh_get(endpoint)
  } else {
    .gh_get(endpoint, ref = git_ref)
  }
  txt <- rawToChar(jsonlite::base64_dec(gsub("\\s", "", res$content)))
  .parse_description_text(txt)
}

#' Find the commit date of a reference
#'
#' @inheritParams .pkg-params
#' @returns A `POSIXct` date, or `NA` if it can't be determined.
#' @keywords internal
.ref_commit_date <- function(ref) {
  tryCatch(
    {
      commitish <- switch(
        ref$type,
        release = .latest_release_tag(ref$owner, ref$repo),
        default = "HEAD",
        ref$value
      )
      res <- .gh_get(
        paste0("/repos/", ref$owner, "/", ref$repo, "/commits/", commitish)
      )
      as.POSIXct(
        res$commit$committer$date,
        format = "%Y-%m-%dT%H:%M:%SZ",
        tz = "UTC"
      )
    },
    error = function(e) as.POSIXct(NA)
  )
}

# Collection -------------------------------------------------------------------

#' Collect all Gilead references in a dependency tree
#'
#' @inheritParams .pkg-params
#' @returns A list with `candidates` (a data frame of Gilead references and who
#'   requested them), `descs` (parsed `DESCRIPTION`s keyed by reference),
#'   `failed` (references whose `DESCRIPTION` couldn't be fetched), and
#'   `other_remotes` (non-Gilead `Remotes` entries).
#' @keywords internal
.collect_gilead_tree <- function(roots, dep_types) {
  state <- new.env(parent = emptyenv())
  state$local_pkgs <- .roots_field(roots, "local")
  state$gilead_roots <- .roots_field(roots, "gilead")
  state$dep_types <- dep_types
  state$candidates <- .empty_candidates()
  state$other_remotes <- .empty_other_remotes()
  state$descs <- list()
  state$failed <- character()
  state$found <- 0L
  state$pins <- cbind(
    .parse_remote_refs(character()),
    requested_by = character(),
    order = integer()
  )
  state$reached <- state$gilead_roots
  for (root in roots) {
    .collect_root(state, root, dep_types$direct)
  }
  .collect_pending(state)

  rownames(state$candidates) <- NULL
  rownames(state$other_remotes) <- NULL
  list(
    candidates = state$candidates,
    descs = state$descs,
    failed = unique(state$failed),
    other_remotes = state$other_remotes
  )
}

#' Collect the references requested by a root
#'
#' @inheritParams .pkg-params
#' @param root (`list`) A single root.
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.collect_root <- function(state, root, types) {
  if (root$kind == "local") {
    .add_remotes(state, root$desc, root$label, types, TRUE)
  } else if (root$kind == "gilead") {
    .add_candidates(state, root$ref, root$label, TRUE)
    desc <- .fetch_into_tree(state, root$ref)
    .add_remotes(state, desc, root$ref$ref, types, TRUE)
  }
  invisible()
}

#' Collect references from candidates until none are left to fetch
#'
#' Only `Remotes` for indirect dependency types count, except for packages
#' requested in `pkg`, which also use the direct dependency types (even if
#' another reference wins).
#'
#' @inheritParams .pkg-params
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.collect_pending <- function(state) {
  repeat {
    pending <- setdiff(
      unique(state$candidates$ref),
      c(names(state$descs), state$failed)
    )
    if (!length(pending)) {
      return(invisible())
    }
    for (key in pending) {
      ref <- state$candidates[match(key, state$candidates$ref), , drop = FALSE]
      desc <- .fetch_into_tree(state, ref)
      types <- state$dep_types$indirect
      if (ref$package %in% state$gilead_roots) {
        types <- union(types, state$dep_types$direct)
      }
      .add_remotes(state, desc, key, types, FALSE)
    }
  }
}

#' Fetch a DESCRIPTION and record the result
#'
#' @inheritParams .pkg-params
#' @returns A parsed `DESCRIPTION`, or `NULL` (with a warning) if it can't be
#'   fetched.
#' @keywords internal
.fetch_into_tree <- function(state, ref) {
  tryCatch(
    state$descs[[ref$ref]] <- .fetch_gilead_description(ref),
    error = function(e) {
      cli::cli_warn(
        c(
          "Can't fetch the {.file DESCRIPTION} for {.val {ref$ref}}.",
          "x" = conditionMessage(e)
        ),
        class = "gsm.utils-warning-pkg_fetch"
      )
      state$failed <- c(state$failed, ref$ref)
      NULL
    }
  )
}

#' Record the Remotes of a DESCRIPTION
#'
#' Only `Remotes` (and `Config/Needs/*` references) for dependencies of `types`
#' count, except for roots (`is_local`), whose `Remotes` apply anywhere in the
#' tree. Gilead references to local packages are ignored. Gilead `Remotes` of
#' roots for other packages are held until a followed dependency (or `pkg`)
#' reaches that package (see [.release_pins()]), but keep their place in the
#' order found. Non-Gilead `Remotes` of roots are filtered to needed packages
#' when planning (see [.other_dep_refs()]).
#'
#' @inheritParams .pkg-params
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.add_remotes <- function(state, desc, requested_by, types, is_local) {
  refs <- .parse_remote_refs(c(desc$remotes, .needs_refs(desc, types)))
  refs <- refs[!is.na(refs$package), , drop = FALSE]
  deps <- .desc_deps(desc, types)
  is_dep <- refs$package %in% deps
  gilead <- refs$gilead & !refs$package %in% state$local_pkgs
  if (is_local) {
    pins <- refs[gilead & !is_dep, , drop = FALSE]
    pins$requested_by <- rep_len(requested_by, nrow(pins))
    pins$order <- .next_order(state, nrow(pins))
    state$pins <- rbind(state$pins, pins)
  }
  .add_candidates(
    state,
    .normalize_default_refs(refs[gilead & is_dep, , drop = FALSE]),
    requested_by,
    is_local
  )
  .add_other_remotes(
    state,
    refs[!refs$gilead & (is_dep | is_local), , drop = FALSE],
    requested_by,
    is_local
  )
  .release_pins(state, deps)
}

#' Add held root pins for reached packages
#'
#' @inheritParams .pkg-params
#' @param packages (`character`) Packages reached by a followed dependency.
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.release_pins <- function(state, packages) {
  state$reached <- union(state$reached, packages)
  release <- state$pins$package %in% state$reached
  if (!any(release)) {
    return(invisible())
  }
  pins <- state$pins[release, , drop = FALSE]
  state$pins <- state$pins[!release, , drop = FALSE]
  refs <- pins[setdiff(names(pins), c("requested_by", "order"))]
  .add_candidates(
    state,
    .normalize_default_refs(refs),
    pins$requested_by,
    TRUE,
    pins$order
  )
}

#' Record Gilead candidates
#'
#' @inheritParams .pkg-params
#' @param order (`integer`) Positions in the order found, or `NULL` for the
#'   next positions (see [.next_order()]).
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.add_candidates <- function(state, refs, requested_by, is_local, order = NULL) {
  n <- nrow(refs)
  rows <- cbind(
    refs,
    requested_by = rep_len(requested_by, n),
    is_local = rep_len(is_local, n),
    order = order %||% .next_order(state, n),
    stringsAsFactors = FALSE
  )
  state$candidates <- rbind(state$candidates, rows)
  invisible()
}

#' Reserve positions in the order found
#'
#' @inheritParams .pkg-params
#' @param n (`integer`) Number of positions.
#' @returns An integer vector of `n` positions; `state` is updated.
#' @keywords internal
.next_order <- function(state, n) {
  order <- state$found + seq_len(n)
  state$found <- state$found + n
  order
}

#' Record non-Gilead Remotes
#'
#' @inheritParams .pkg-params
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.add_other_remotes <- function(state, refs, requested_by, is_local) {
  rows <- data.frame(
    package = refs$package,
    ref = refs$input,
    requested_by = rep_len(requested_by, nrow(refs)),
    is_local = rep_len(is_local, nrow(refs)),
    stringsAsFactors = FALSE
  )
  state$other_remotes <- rbind(state$other_remotes, rows)
  invisible()
}

#' Empty candidates table
#'
#' @returns A zero-row data frame with the columns of `candidates` from
#'   [.collect_gilead_tree()].
#' @keywords internal
.empty_candidates <- function() {
  cbind(
    .parse_remote_refs(character()),
    requested_by = character(),
    is_local = logical(),
    order = integer()
  )
}

#' Empty non-Gilead Remotes table
#'
#' @returns A zero-row data frame with the columns of `other_remotes` from
#'   [.collect_gilead_tree()].
#' @keywords internal
.empty_other_remotes <- function() {
  data.frame(
    package = character(),
    ref = character(),
    requested_by = character(),
    is_local = logical(),
    stringsAsFactors = FALSE
  )
}

#' Bind data frames, with a fallback for no rows
#'
#' @param rows (`list`) Data frames to bind.
#' @param empty (`data.frame`) Result when `rows` is empty.
#' @returns A data frame.
#' @keywords internal
.bind_or_empty <- function(rows, empty) {
  if (!length(rows)) {
    return(empty)
  }
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out
}

# Resolution -------------------------------------------------------------------

#' Choose a winning reference for each Gilead package
#'
#' @param candidates (`data.frame`) Candidates from [.collect_gilead_tree()].
#' @inheritParams .pkg-params
#' @returns A data frame with one row per package.
#' @keywords internal
.resolve_gilead_winners <- function(candidates, failed = character()) {
  winners <- purrr::map(unique(candidates$package), function(package) {
    .choose_gilead_winner(
      candidates[candidates$package == package, , drop = FALSE],
      failed
    )
  })
  .bind_or_empty(
    winners,
    data.frame(
      package = character(),
      ref = character(),
      install_ref = character(),
      requested_by = character(),
      conflict = logical(),
      alternatives = character(),
      stringsAsFactors = FALSE
    )
  )
}

#' Choose a winning reference for one Gilead package
#'
#' @param cands (`data.frame`) Candidates for a single package.
#' @inheritParams .pkg-params
#' @returns A one-row data frame (see [.resolve_gilead_winners()]).
#' @keywords internal
.choose_gilead_winner <- function(cands, failed = character()) {
  refs <- .dedupe_candidates(cands)
  best <- .best_candidates(refs, failed)
  chosen <- best[.break_tie(best), , drop = FALSE]
  others <- refs[refs$ref != chosen$ref, , drop = FALSE]
  data.frame(
    package = chosen$package,
    ref = chosen$ref,
    install_ref = chosen$install_ref,
    requested_by = chosen$requested_by,
    conflict = nrow(others) > 0,
    alternatives = .format_alternatives(others),
    stringsAsFactors = FALSE
  )
}

#' Merge identical candidates
#'
#' @inheritParams .choose_gilead_winner
#' @returns `cands` with one row per reference (the highest-ranked of
#'   identical references), in the order found.
#' @keywords internal
.dedupe_candidates <- function(cands) {
  cands <- cands[order(cands$order), , drop = FALSE]
  out <- purrr::map(unique(cands$ref), function(key) {
    rows <- cands[cands$ref == key, , drop = FALSE]
    best <- rows[
      which.min(.gilead_ref_tier(rows$type, rows$is_local)),
      ,
      drop = FALSE
    ]
    best$order <- rows$order[[1]]
    best$requested_by <- paste(unique(rows$requested_by), collapse = ", ")
    best
  })
  .bind_or_empty(out, cands[0, , drop = FALSE])
}

#' Keep the highest-ranked candidates
#'
#' @param refs (`data.frame`) Deduplicated candidates from
#'   [.dedupe_candidates()].
#' @inheritParams .pkg-params
#' @returns The candidates in the best tier, with a `tier` column, in the order
#'   found. Unavailable candidates are dropped unless nothing else is left.
#' @keywords internal
.best_candidates <- function(refs, failed) {
  pool <- refs[!refs$ref %in% failed, , drop = FALSE]
  if (!nrow(pool)) {
    pool <- refs
  }
  pool$tier <- .gilead_ref_tier(pool$type, pool$is_local)
  best <- pool[pool$tier == min(pool$tier), , drop = FALSE]
  best[order(best$order), , drop = FALSE]
}

#' Break a tie between equally ranked candidates
#'
#' @param best (`data.frame`) Candidates from [.best_candidates()].
#' @returns The row number of the winner.
#' @keywords internal
.break_tie <- function(best) {
  if (nrow(best) == 1) {
    return(1L)
  }
  if (best$tier[[1]] == 5L) {
    return(.most_recent_ref(best))
  }
  winner <- .highest_pr(best)
  .warn_conflict(best, winner)
  winner
}

#' Find the most recently committed reference
#'
#' @inheritParams .break_tie
#' @returns The row number of the most recent reference, or `1` if no dates are
#'   available.
#' @keywords internal
.most_recent_ref <- function(best) {
  dates <- purrr::map_dbl(seq_len(nrow(best)), function(i) {
    as.numeric(.ref_commit_date(best[i, , drop = FALSE]))
  })
  if (all(is.na(dates))) 1L else which.max(dates)
}

#' Find the highest-numbered pull request
#'
#' @inheritParams .break_tie
#' @returns The row number of the highest pull request if all candidates are
#'   pull requests, and `1` otherwise.
#' @keywords internal
.highest_pr <- function(best) {
  if (any(best$type != "pr")) {
    return(1L)
  }
  which.max(as.integer(best$value))
}

#' Warn about conflicting references
#'
#' @inheritParams .break_tie
#' @param winner (`integer`) Row number of the winner.
#' @returns `NULL`, invisibly, after signalling a warning of class
#'   `gsm.utils-warning-pkg_conflict`.
#' @keywords internal
.warn_conflict <- function(best, winner) {
  package <- best$package[[1]]
  cli::cli_warn(
    c(
      "Conflicting references requested for {.pkg {package}}.",
      purrr::set_names(
        sprintf(
          "{.val %s} (requested by %s)",
          .cli_escape(best$ref),
          .cli_escape(best$requested_by)
        ),
        rep("*", nrow(best))
      ),
      "i" = "Using {.val {best$ref[[winner]]}}."
    ),
    class = "gsm.utils-warning-pkg_conflict"
  )
}

#' Describe alternative references
#'
#' @param others (`data.frame`) Candidates that didn't win.
#' @returns A string, or `NA` if there are no alternatives.
#' @keywords internal
.format_alternatives <- function(others) {
  if (!nrow(others)) {
    return(NA_character_)
  }
  paste(
    sprintf("%s (requested by %s)", others$ref, others$requested_by),
    collapse = "; "
  )
}

#' Escape braces for cli
#'
#' @param x (`character`) Text to escape.
#' @returns `x` with `{` and `}` doubled.
#' @keywords internal
.cli_escape <- function(x) {
  gsub("}", "}}", gsub("{", "{{", x, fixed = TRUE), fixed = TRUE)
}

# Planning ---------------------------------------------------------------------

#' Plan installation steps
#'
#' Local packages are never installed from a remote reference. When `pkg` is
#' `NULL` and a Gilead package hard-depends on the local package (a circular
#' dependency), the local package is installed from `root` without
#' dependencies, but only if it isn't installed yet (or is installed at a
#' version below what the Gilead package requires).
#'
#' @inheritParams .pkg-params
#' @inheritParams pkg
#' @returns A list with `other_roots` (non-Gilead references from `pkg`),
#'   `deps` (non-Gilead dependency references), `min_versions` (minimum
#'   versions of non-Gilead packages; see [.min_versions()]), `gilead` (Gilead
#'   packages in installation order), `installs` (packages to install
#'   without dependencies, in installation order; see [.install_rows()]), and
#'   `dep_types`.
#' @keywords internal
.plan_installs <- function(roots, tree, resolved, dep_types, lib) {
  descs <- purrr::map(
    purrr::set_names(resolved$ref, resolved$package),
    function(ref) tree$descs[[ref]]
  )
  needs <- .collect_needs(roots, descs, dep_types)
  local_installs <- .local_installs(
    roots,
    needs$needed_by,
    needs$local_min_versions,
    lib
  )
  installs <- .install_rows(
    needs$gilead,
    local_installs,
    descs,
    resolved,
    needs$needed_by
  )
  sources <- c(
    .roots_field(roots, "local", "label"),
    resolved$ref[resolved$package %in% needs$gilead]
  )
  other_remotes <- tree$other_remotes[
    tree$other_remotes$requested_by %in% sources,
    ,
    drop = FALSE
  ]
  list(
    other_roots = .roots_field(roots, "other", "install_ref"),
    deps = .other_dep_refs(
      setdiff(needs$other, .roots_field(roots, "other")),
      other_remotes
    ),
    min_versions = needs$min_versions,
    gilead = installs$package[installs$kind == "gilead"],
    installs = installs,
    dep_types = dep_types
  )
}

#' Find the packages needed by the roots
#'
#' @inheritParams .pkg-params
#' @returns A list with `gilead` (needed Gilead packages), `other` (needed
#'   non-Gilead packages), `min_versions` (minimum versions of `other`; see
#'   [.min_versions()]), `needed_by` (a list, named by local package, of
#'   Gilead packages that hard-depend on it), and `local_min_versions`
#'   (minimum versions of local packages required by those Gilead packages).
#' @keywords internal
.collect_needs <- function(roots, descs, dep_types) {
  state <- new.env(parent = emptyenv())
  state$descs <- descs
  state$local_pkgs <- .roots_field(roots, "local")
  state$gilead <- character()
  state$other <- character()
  state$versions <- .parse_dep_field(NA, character())
  state$local_versions <- .parse_dep_field(NA, character())
  state$queue <- character()
  state$queued <- character()
  state$needed_by <- list()

  for (root in roots) {
    .need_root(state, root, dep_types$direct)
  }
  while (length(state$queue)) {
    package <- state$queue[[1]]
    state$queue <- state$queue[-1]
    .need_gilead(state, package, dep_types$indirect)
  }
  list(
    gilead = state$gilead,
    other = state$other,
    min_versions = .min_versions(state$versions),
    needed_by = state$needed_by,
    local_min_versions = .min_versions(state$local_versions)
  )
}

#' Record the packages needed by a root
#'
#' @inheritParams .collect_root
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.need_root <- function(state, root, types) {
  if (root$kind == "local") {
    .need_packages(state, .dep_rows(root$desc, types))
  } else if (root$kind == "gilead") {
    state$gilead <- union(state$gilead, root$package)
    .need_gilead(state, root$package, types)
  }
  invisible()
}

#' Record the packages needed by a Gilead package
#'
#' Also records which local packages it hard-depends on, and their minimum
#' versions.
#'
#' @inheritParams .pkg-params
#' @param package (`string`) A Gilead package.
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.need_gilead <- function(state, package, types) {
  desc <- state$descs[[package]]
  .need_packages(state, .dep_rows(desc, types))
  hard <- .dep_rows(desc, .hard_dep_types)
  hard <- hard[hard$package %in% state$local_pkgs, , drop = FALSE]
  state$local_versions <- rbind(state$local_versions, hard)
  for (local_pkg in unique(hard$package)) {
    state$needed_by[[local_pkg]] <- union(
      state$needed_by[[local_pkg]],
      package
    )
  }
  invisible()
}

#' Record needed packages
#'
#' Gilead packages not yet followed as dependencies are queued so their own
#' dependencies (of the indirect types) are found, even if they're also in
#' `pkg`. Version requirements of non-Gilead packages are recorded.
#'
#' @inheritParams .pkg-params
#' @param deps (`data.frame`) Needed packages, from [.dep_rows()].
#' @returns `NULL`, invisibly; `state` is updated.
#' @keywords internal
.need_packages <- function(state, deps) {
  deps <- deps[
    !deps$package %in% c(.base_packages, state$local_pkgs),
    ,
    drop = FALSE
  ]
  is_gilead <- deps$package %in% names(state$descs)
  new_gilead <- setdiff(deps$package[is_gilead], state$queued)
  state$gilead <- union(state$gilead, new_gilead)
  state$queued <- c(state$queued, new_gilead)
  state$queue <- c(state$queue, new_gilead)
  state$other <- union(state$other, deps$package[!is_gilead])
  state$versions <- rbind(state$versions, deps[!is_gilead, , drop = FALSE])
  invisible()
}

#' Choose local packages to install
#'
#' @inheritParams .pkg-params
#' @inheritParams pkg
#' @param needed_by (`list`) Gilead packages that need each local package, from
#'   [.collect_needs()].
#' @param min_versions (`character`) Minimum versions of local packages, named
#'   by package, from [.collect_needs()].
#' @returns The local roots to install: `local::` requests, and local packages
#'   that are needed but not installed (or installed at a version below the
#'   required minimum).
#' @keywords internal
.local_installs <- function(roots, needed_by, min_versions, lib) {
  roots <- purrr::keep(roots, function(root) root$kind == "local")
  purrr::keep(roots, function(root) {
    !is.null(root$install_ref) ||
      (length(needed_by[[root$package]]) > 0 &&
        !.is_pkg_installed(
          root$package,
          lib,
          unname(min_versions[root$package])
        ))
  })
}

#' Build the table of packages to install without dependencies
#'
#' @param gilead (`character`) Needed Gilead packages.
#' @param local_installs (`list`) Local roots from [.local_installs()].
#' @inheritParams .local_installs
#' @inheritParams .pkg-params
#' @returns A data frame with columns `package`, `ref`, `kind` (`"gilead"` or
#'   `"local"`), and `needed_by` (for local packages), in installation order.
#' @keywords internal
.install_rows <- function(gilead, local_installs, descs, resolved, needed_by) {
  local_pkgs <- .roots_field(local_installs, "local")
  deps <- c(
    purrr::map(descs[gilead], function(desc) .desc_deps(desc, .hard_dep_types)),
    purrr::map(
      purrr::set_names(local_installs, local_pkgs),
      function(root) .desc_deps(root$desc, .hard_dep_types)
    )
  )
  ordered <- .order_gilead_installs(c(gilead, local_pkgs), deps)
  is_local <- ordered %in% local_pkgs
  local_refs <- purrr::map_chr(local_installs, function(root) {
    root$install_ref %||% paste0("local::", root$path)
  })
  data.frame(
    package = ordered,
    ref = ifelse(
      is_local,
      local_refs[match(ordered, local_pkgs)],
      resolved$install_ref[match(ordered, resolved$package)]
    ),
    kind = ifelse(is_local, "local", "gilead"),
    needed_by = purrr::map_chr(ordered, function(package) {
      if (package %in% local_pkgs) {
        paste(needed_by[[package]], collapse = ", ")
      } else {
        NA_character_
      }
    }),
    stringsAsFactors = FALSE
  )
}

#' Check whether a package is installed
#'
#' @param package (`string`) Package name.
#' @param min_version (`string`) Minimum version, or `NA` for any version.
#' @inheritParams pkg
#' @returns `TRUE` if the package is installed in `lib` or [.libPaths()] (at
#'   `min_version` or higher).
#' @keywords internal
.is_pkg_installed <- function(package, lib, min_version = NA) {
  paths <- find.package(
    package,
    lib.loc = unique(c(lib, .libPaths())),
    quiet = TRUE
  )
  if (!length(paths)) {
    return(FALSE)
  }
  if (is.na(min_version)) {
    return(TRUE)
  }
  version <- read.dcf(fs::path(paths[[1]], "DESCRIPTION"), fields = "Version")
  package_version(version[[1]]) >= package_version(min_version)
}

#' Use non-Gilead Remotes for dependencies
#'
#' @param packages (`character`) Needed non-Gilead packages.
#' @param other_remotes (`data.frame`) Non-Gilead `Remotes` from
#'   [.collect_gilead_tree()], from the local packages and needed winning
#'   references only.
#' @returns A character vector of references, preferring `Remotes` requested by
#'   the local package (or `pkg`), then the first found.
#' @keywords internal
.other_dep_refs <- function(packages, other_remotes) {
  other_remotes <- other_remotes[
    order(!other_remotes$is_local, seq_len(nrow(other_remotes))),
    ,
    drop = FALSE
  ]
  purrr::map_chr(packages, function(package) {
    refs <- other_remotes$ref[other_remotes$package == package]
    if (length(refs)) refs[[1]] else package
  })
}

#' Find the highest minimum version of each dependency
#'
#' @param deps (`data.frame`) Dependency rows (see [.parse_dep_field()]).
#' @returns A character vector of versions, named by package.
#' @keywords internal
.min_versions <- function(deps) {
  valid <- !is.na(package_version(deps$version, strict = FALSE))
  deps <- deps[!is.na(deps$version) & valid, , drop = FALSE]
  versions <- purrr::map_chr(
    split(deps$version, deps$package),
    function(v) v[[order(package_version(v), decreasing = TRUE)[[1]]]]
  )
  versions[unique(deps$package)]
}

#' Write a DESCRIPTION that requires minimum versions
#'
#' pak doesn't support version ranges in references (such as `pkg@>=1.0.0`),
#' but it does respect version requirements of a `deps::` reference. Packages
#' requested from somewhere other than the default repositories (such as
#' `r-lib/cli`) are listed in `Remotes`, so pak resolves the requirement from
#' the requested source.
#'
#' @param refs (`character`) Package references in the pak calls.
#' @param min_versions (`character`) Minimum versions, named by package, from
#'   [.min_versions()].
#' @param dir (`string`) Directory to write the `DESCRIPTION` to.
#' @returns A `deps::` reference, or `NULL` if no package in `refs` has a
#'   minimum version.
#' @keywords internal
.requirements_ref <- function(refs, min_versions, dir) {
  parsed <- .parse_remote_refs(refs)
  packages <- intersect(parsed$package, names(min_versions))
  if (!length(packages)) {
    return(NULL)
  }
  remotes <- refs[parsed$package %in% packages & refs != parsed$package]
  fs::dir_create(dir)
  writeLines(
    c(
      "Package: gsm.utils.requirements",
      "Version: 0.0.0",
      paste0(
        "Imports: ",
        paste0(packages, " (>= ", min_versions[packages], ")", collapse = ", ")
      ),
      if (length(remotes)) paste0("Remotes: ", paste(remotes, collapse = ", "))
    ),
    fs::path(dir, "DESCRIPTION")
  )
  paste0("deps::", dir)
}

#' Order packages so dependencies are installed first
#'
#' @param packages (`character`) Packages to order.
#' @param deps (`list`) Named list of dependencies for each package.
#' @returns A character vector of `packages`, dependencies first. Packages in
#'   dependency cycles keep their original relative order at the end.
#' @keywords internal
.order_gilead_installs <- function(packages, deps) {
  ordered <- character()
  remaining <- packages
  repeat {
    ready <- purrr::keep(remaining, function(package) {
      all(intersect(deps[[package]], remaining) == package)
    })
    if (!length(ready)) {
      return(c(ordered, remaining))
    }
    ordered <- c(ordered, ready)
    remaining <- setdiff(remaining, ready)
  }
}

# Installation -----------------------------------------------------------------

#' Install packages with pak
#'
#' @inheritParams pkg
#' @returns The result of [pak::pkg_install()].
#' @keywords internal
.pak_install <- function(pkg, lib, upgrade, ask, dependencies) {
  pak::pkg_install(
    pkg,
    lib = lib,
    upgrade = upgrade,
    ask = ask,
    dependencies = dependencies
  )
}

#' Ask the user whether to continue
#'
#' @param question (`string`) The question to ask.
#' @returns `TRUE` if the user answers yes.
#' @keywords internal
.ask_to_continue <- function(question) {
  answer <- readline(paste0("? ", question, " (Y/n) "))
  tolower(trimws(answer)) %in% c("", "y", "yes", "yeah", "yep")
}

# Lets tests mock base::readline().
readline <- NULL

#' Run an installation plan
#'
#' @inheritParams .pkg-params
#' @inheritParams pkg
#' @returns A named character vector of pak's `lib_status` for each package in
#'   `plan$installs` (such as `"new"`, `"update"`, or `"current"`), or `NULL`
#'   if the user cancelled.
#' @keywords internal
.run_install_plan <- function(plan, lib, upgrade, ask, dependencies) {
  dir <- tempfile("pkg-requirements-")
  on.exit(unlink(dir, recursive = TRUE), add = TRUE)
  calls <- .other_calls(plan, dependencies, dir)
  installs <- plan$installs
  if (ask && !.confirm_installs(calls, installs$ref, lib, upgrade)) {
    return(NULL)
  }
  tryCatch(
    for (call in calls) {
      .pak_install(call$pkg, lib, upgrade, FALSE, call$dependencies)
    },
    error = function(e) .abort_partial_install(installs$ref, 0L, e)
  )
  status <- purrr::set_names(
    rep(NA_character_, nrow(installs)),
    installs$package
  )
  for (i in seq_len(nrow(installs))) {
    status[[i]] <- tryCatch(
      .install_without_deps(installs[i, , drop = FALSE], lib),
      error = function(e) .abort_partial_install(installs$ref, i, e)
    )
  }
  status
}

#' Abort after a failed installation
#'
#' @param refs (`character`) Gilead and local references in the installation
#'   plan.
#' @param i (`integer`) Index of the reference that failed, or `0` if
#'   installing non-Gilead packages failed.
#' @param parent (`condition`) The error from pak.
#' @returns Nothing; always errors.
#' @keywords internal
.abort_partial_install <- function(refs, i, parent) {
  done <- refs[seq_along(refs) < i]
  todo <- refs[seq_along(refs) >= i]
  cli::cli_abort(
    c(
      if (i > 0) {
        "Can't install {.val {refs[[i]]}}."
      } else {
        "Can't install non-Gilead packages."
      },
      "v" = if (length(done)) "Already installed: {.val {done}}.",
      "x" = if (length(todo)) "Not installed: {.val {todo}}."
    ),
    parent = parent,
    call = NULL,
    class = "gsm.utils-error-pkg_install"
  )
}

#' Plan pak calls for non-Gilead packages
#'
#' Non-Gilead dependencies are installed in one call that follows the indirect
#' dependency types. Non-Gilead packages from `pkg` join that call unless they
#' need different `dependencies`. The first call includes a `deps::` reference
#' for minimum versions of packages in either call (see [.requirements_ref()])
#' if needed. If the indirect types don't include `Imports` (where the
#' minimum versions are listed), the `deps::` reference gets its own call
#' instead, which also installs the packages with minimum versions.
#'
#' @inheritParams .pkg-params
#' @inheritParams pkg
#' @param dir (`string`) Directory for the `DESCRIPTION` file of
#'   [.requirements_ref()].
#' @returns A list of calls, each a list with `pkg` and `dependencies`.
#' @keywords internal
.other_calls <- function(plan, dependencies, dir) {
  indirect <- plan$dep_types$indirect
  same_deps <- setequal(plan$dep_types$direct, indirect)
  first <- c(if (same_deps) plan$other_roots, plan$deps)
  second <- if (!same_deps) plan$other_roots
  requirements <- .requirements_ref(c(first, second), plan$min_versions, dir)
  calls <- if (is.null(requirements) || "Imports" %in% indirect) {
    list(list(
      pkg = c(first, requirements),
      dependencies = .pak_dependencies(indirect)
    ))
  } else {
    required <- .parse_remote_refs(first)$package %in% names(plan$min_versions)
    list(
      list(
        pkg = first[!required],
        dependencies = .pak_dependencies(indirect)
      ),
      list(
        pkg = requirements,
        dependencies = list(direct = "Imports", indirect = indirect)
      )
    )
  }
  calls <- c(calls, list(list(pkg = second, dependencies = dependencies)))
  purrr::keep(calls, function(call) length(call$pkg) > 0)
}

#' Build pak's `dependencies` argument for dependencies
#'
#' @inheritParams .pkg-params
#' @returns `NA` for hard dependencies, `FALSE` for none, and otherwise a list
#'   that follows `types` for the packages and their dependencies.
#' @keywords internal
.pak_dependencies <- function(types) {
  if (setequal(types, .hard_dep_types)) {
    return(NA)
  }
  if (!length(types)) {
    return(FALSE)
  }
  list(direct = types, indirect = types)
}

#' Find the packages pak would install or update
#'
#' Resolves the packages with [pak::lockfile_create()], without installing
#' anything.
#'
#' @inheritParams pkg
#' @returns A character vector of packages that aren't already installed in
#'   `lib` at the version pak would choose.
#' @keywords internal
.pak_plan <- function(pkg, lib, upgrade, dependencies) {
  lockfile <- tempfile(fileext = ".lock")
  on.exit(unlink(lockfile))
  suppressMessages(pak::lockfile_create(
    pkg,
    lockfile = lockfile,
    lib = lib,
    upgrade = upgrade,
    dependencies = dependencies
  ))
  packages <- jsonlite::read_json(lockfile)$packages
  packages <- purrr::keep(packages, function(p) {
    !p$type %in% c("installed", "deps")
  })
  unique(purrr::map_chr(packages, "package"))
}

#' Confirm the installation plan
#'
#' Doesn't ask if there's nothing to install.
#'
#' @param calls (`list`) pak calls for non-Gilead packages, from
#'   [.other_calls()].
#' @param refs (`character`) Gilead and local references to install without
#'   dependencies.
#' @inheritParams pkg
#' @returns `TRUE` if the user wants to continue.
#' @keywords internal
.confirm_installs <- function(calls, refs, lib, upgrade) {
  other <- purrr::map(calls, function(call) {
    .pak_plan(call$pkg, lib, upgrade, call$dependencies)
  })
  n_other <- length(unique(unlist(other)))
  if (!n_other && !length(refs)) {
    return(TRUE)
  }
  parts <- c(
    if (n_other) cli::pluralize("{n_other} non-Gilead dependenc{?y/ies}"),
    if (length(refs)) {
      cli::pluralize("th{?is/ese} {length(refs)} gsm package{?s}")
    }
  )
  cli::cli_inform(c(
    paste0(
      "Will install ",
      paste(parts, collapse = " and "),
      if (length(refs)) ":" else "."
    ),
    purrr::set_names(.cli_escape(refs), rep("*", length(refs)))
  ))
  if (.ask_to_continue("Do you want to continue")) {
    return(TRUE)
  }
  cli::cli_inform(c("x" = "Installation cancelled."))
  FALSE
}

#' Install one package without dependencies
#'
#' pak's messages are suppressed; errors and warnings still surface.
#'
#' @param install (`data.frame`) A single row from [.install_rows()].
#' @inheritParams pkg
#' @returns pak's `lib_status` for the package (such as `"new"`, `"update"`,
#'   or `"current"`), or `NA` if pak doesn't report it.
#' @keywords internal
.install_without_deps <- function(install, lib) {
  res <- suppressMessages(.pak_install(
    install$ref,
    lib,
    upgrade = TRUE,
    ask = FALSE,
    dependencies = FALSE
  ))
  if (!is.na(install$needed_by) && nzchar(install$needed_by)) {
    needed_by <- strsplit(install$needed_by, ", ", fixed = TRUE)[[1]]
    cli::cli_inform(c(
      "i" = paste0(
        "Installed local {.pkg {install$package}} without dependencies ",
        "because {.pkg {needed_by}} depend{?s/} on it."
      )
    ))
  }
  status <- res$lib_status[res$package %in% install$package]
  if (length(status) == 1) status else NA_character_
}

#' Report installed Gilead references
#'
#' @inheritParams .pkg-params
#' @returns `NULL`, invisibly.
#' @keywords internal
.inform_gilead_resolution <- function(installed) {
  for (i in seq_len(nrow(installed))) {
    .inform_gilead_install(installed[i, , drop = FALSE])
  }
  invisible()
}

#' Report one installed Gilead reference
#'
#' @param row (`data.frame`) A single row of `installed`.
#' @returns `NULL`, invisibly.
#' @keywords internal
.inform_gilead_install <- function(row) {
  action <- if (identical(row$status, "current")) {
    "{.val {row$ref}} is already up to date"
  } else {
    "installed {.val {row$ref}}"
  }
  msg <- paste0(
    "{.pkg {row$package}}: ",
    action,
    " (requested by {row$requested_by})."
  )
  if (row$conflict) {
    cli::cli_inform(c("!" = paste(msg, "Also requested: {row$alternatives}.")))
  } else {
    cli::cli_inform(c("v" = msg))
  }
  invisible()
}
