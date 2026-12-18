desc_text <- function(
  package,
  imports = NULL,
  suggests = NULL,
  remotes = NULL,
  fields = NULL
) {
  fields <- c(
    paste0("Package: ", package),
    if (length(imports)) paste0("Imports: ", paste(imports, collapse = ", ")),
    if (length(suggests)) {
      paste0("Suggests: ", paste(suggests, collapse = ", "))
    },
    if (length(remotes)) paste0("Remotes: ", paste(remotes, collapse = ", ")),
    if (length(fields)) paste0(names(fields), ": ", fields)
  )
  paste(fields, collapse = "\n")
}

local_fake_gh <- function(env = parent.frame()) {
  desc <- list(content = jsonlite::base64_enc(desc_text("gsm.core")))
  commit <- list(commit = list(committer = list(date = "2026-01-02T03:04:05Z")))
  repo <- "/repos/Gilead-Public/gsm.core"
  responses <- list(list(default_branch = "dev"), list(tag_name = "v1.0.0"))
  responses <- c(responses, rep(list(desc), 4), rep(list(commit), 2))
  names(responses) <- paste0(
    repo,
    c(
      "",
      "/releases/latest",
      "/contents/DESCRIPTION@refs/pull/3/head",
      "/contents/sub/DESCRIPTION@v1.0.0",
      "/contents/DESCRIPTION",
      "/contents/DESCRIPTION@dev",
      "/commits/v1.0.0",
      "/commits/HEAD"
    )
  )
  local_mocked_bindings(
    gh = function(endpoint, ref = NULL) {
      responses[[paste(c(endpoint, ref), collapse = "@")]] %||%
        stop("Not Found (HTTP 404).")
    },
    .package = "gh",
    .env = env
  )
}

local_fake_github <- function(
  descs,
  dates = list(),
  branches = list(),
  env = parent.frame()
) {
  local_mocked_bindings(
    .default_branch = function(owner, repo) {
      branches[[paste0(owner, "/", repo)]] %||% NA_character_
    },
    .fetch_gilead_description = function(ref) {
      txt <- descs[[ref$ref]]
      if (is.null(txt)) {
        stop("Not Found (HTTP 404).")
      }
      .parse_description_text(txt)
    },
    .ref_commit_date = function(ref) {
      as.POSIXct(dates[[ref$ref]] %||% NA, tz = "UTC")
    },
    .env = env
  )
}

local_fake_pak <- function(status = list(), env = parent.frame()) {
  calls <- new.env()
  calls$calls <- list()
  calls$plans <- list()
  split_refs <- function(pkg) {
    is_req <- startsWith(pkg, "deps::")
    requires <- purrr::map_chr(sub("^deps::", "", pkg[is_req]), function(dir) {
      read.dcf(fs::path(dir, "DESCRIPTION"), fields = "Imports")[[1]]
    })
    list(pkg = pkg[!is_req], requires = if (length(requires)) requires)
  }
  local_mocked_bindings(
    pkg_install = function(pkg, lib, upgrade, ask, dependencies) {
      refs <- split_refs(pkg)
      pkg <- refs$pkg
      calls$calls[[length(calls$calls) + 1]] <- list(
        pkg = pkg,
        requires = refs$requires,
        upgrade = upgrade,
        ask = ask,
        dependencies = dependencies
      )
      lib_status <- purrr::map_chr(pkg, ~ status[[.x]] %||% "new")
      if ("error" %in% lib_status) {
        stop("Failed to build.")
      }
      cli::cli_inform(c("v" = "pak installed {.val {pkg}}."))
      data.frame(package = .parse_remote_refs(pkg)$package, lib_status)
    },
    lockfile_create = function(pkg, lockfile, lib, upgrade, dependencies) {
      refs <- split_refs(pkg)
      calls$plans[[length(calls$plans) + 1]] <- list(
        pkg = refs$pkg,
        requires = refs$requires,
        dependencies = dependencies
      )
      packages <- purrr::map(pkg, function(ref) {
        type <- if (startsWith(ref, "deps::")) {
          "deps"
        } else if (identical(status[[ref]], "current")) {
          "installed"
        } else {
          "standard"
        }
        list(package = .parse_remote_refs(ref)$package, type = type)
      })
      jsonlite::write_json(
        list(packages = packages),
        lockfile,
        auto_unbox = TRUE
      )
    },
    .package = "pak",
    .env = env
  )
  calls
}

local_pkg_dir <- function(txt, env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  writeLines(txt, fs::path(dir, "DESCRIPTION"))
  dir
}

local_core_fixture <- function(env = parent.frame()) {
  local_fake_github(
    list("Gilead-Public/gsm.core@dev" = desc_text("gsm.core")),
    env = env
  )
  local_pkg_dir(
    desc_text(
      "gsm.local",
      imports = "gsm.core",
      remotes = "Gilead-Public/gsm.core@dev"
    ),
    env = env
  )
}

candidate_rows <- function(refs, requested_by = "x", is_local = FALSE) {
  parsed <- .parse_remote_refs(refs)
  cbind(
    parsed,
    requested_by = rep_len(requested_by, length(refs)),
    is_local = rep_len(is_local, length(refs)),
    order = seq_along(refs),
    stringsAsFactors = FALSE
  )
}

local_dependencies_fixture <- function(env = parent.frame()) {
  local_fake_github(
    list(
      "Gilead-Public/gsm.core@dev" = desc_text(
        "gsm.core",
        imports = "rlang",
        suggests = c("gsm.mapping", "testthat"),
        remotes = c("Gilead-Public/gsm.mapping@dev", "r-lib/testthat")
      ),
      "Gilead-Public/gsm.kri@dev" = desc_text(
        "gsm.kri",
        imports = "gsm.core",
        remotes = "Gilead-Public/gsm.core@dev"
      ),
      "Gilead-Public/gsm.mapping@dev" = desc_text("gsm.mapping"),
      "Gilead-Public/gsm.core@main" = desc_text("gsm.core", imports = "rlang")
    ),
    env = env
  )
}

local_circular_fixture <- function(env = parent.frame()) {
  dir <- local_pkg_dir(
    desc_text(
      "gsm.local",
      imports = "cli",
      suggests = "gsm.datasim",
      remotes = "Gilead-Public/gsm.datasim@dev"
    ),
    env = env
  )
  local_fake_github(
    list(
      "Gilead-Public/gsm.datasim@dev" = desc_text(
        "gsm.datasim",
        imports = c("gsm.local (>= 1.5.0)", "dplyr"),
        remotes = "Gilead-Public/gsm.local#42"
      ),
      "Gilead-Public/gsm.local#42" = desc_text("gsm.local", imports = "cli")
    ),
    env = env
  )
  dir
}
