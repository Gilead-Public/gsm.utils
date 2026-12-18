test_that(".parse_remote_refs() parses pak-style references (#165)", {
  refs <- .parse_remote_refs(c(
    "foo=Gilead-Public/gsm.core@dev",
    "gsm.kri=Gilead-BioStats/gsm.kri#12",
    "github::Gilead-Public/workr/sub@*release",
    "Gilead-Public/gsm.mapping@main",
    "Gilead-Public/gsm.mapping@v1.2.0",
    "Gilead-Public/gsm.mapping",
    "r-lib/cli@main",
    "dplyr",
    "url::https://example.com/a.tar.gz",
    "url::https://example.com/src/b_1.0.tar.gz",
    "git::https://gitlab.com/org/c.git@v1",
    "bioc::d",
    "url::https://example.com/download?id=1"
  ))
  expect_equal(
    refs$package,
    c(
      "foo",
      "gsm.kri",
      "workr",
      rep("gsm.mapping", 3),
      "cli",
      "dplyr",
      letters[1:4],
      NA
    )
  )
  expect_equal(
    refs$type,
    c("dev", "pr", "release", "main", "ref", "default", "main", rep(NA, 6))
  )
  expect_equal(refs$gilead, c(rep(TRUE, 6), rep(FALSE, 7)))
  expect_equal(
    refs$install_ref[1:2],
    c("foo=Gilead-Public/gsm.core@dev", "Gilead-BioStats/gsm.kri#12")
  )
  expect_equal(refs$subdir[[3]], "sub")
  expect_equal(refs$ref[[3]], "Gilead-Public/workr/sub@*release")
  expect_equal(refs$value[[2]], "12")
  expect_equal(
    .guess_ref_package(c(
      "git::https://gitlab.com/org/c.git@feature/fix",
      "git::https://user:pw@gitlab.com/org/c.git",
      "git::git@github.com:org/c.git@v1",
      "dplyr@1.1.1",
      "cran::dplyr@1.1.1"
    )),
    c(rep("c", 3), rep("dplyr", 2))
  )
})

test_that(".gilead_ref_tier() follows the hierarchy (#165)", {
  types <- c("pr", "ref", "dev", "pr", "ref", "dev", "main", "release")
  types <- c(types, "default")
  is_local <- c(TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, TRUE, TRUE)
  expect_equal(
    .gilead_ref_tier(types, is_local),
    c(1L, 1L, 4L, 2L, 3L, 4L, 5L, 5L, 4L)
  )
})

test_that("GitHub helpers query the GitHub API (#165)", {
  local_fake_gh()
  expect_equal(.default_branch("Gilead-Public", "gsm.core"), "dev")
  expect_identical(.default_branch("Gilead-Public", "nope"), NA_character_)

  refs <- .parse_remote_refs(c(
    "Gilead-Public/gsm.core#3",
    "Gilead-Public/gsm.core/sub@*release",
    "Gilead-Public/gsm.core",
    "Gilead-Public/gsm.core@dev"
  ))
  for (i in seq_len(nrow(refs))) {
    expect_equal(.fetch_gilead_description(refs[i, ])$package, "gsm.core")
  }
  expect_equal(
    .ref_commit_date(refs[2, ]),
    as.POSIXct("2026-01-02 03:04:05", tz = "UTC")
  )
  expect_false(is.na(.ref_commit_date(refs[3, ])))
  expect_true(is.na(.ref_commit_date(refs[4, ])))
})

test_that(".normalize_default_refs() uses the default branch (#165)", {
  local_fake_github(
    list(),
    branches = list(
      "Gilead-Public/gsm.core" = "dev",
      "Gilead-Public/gsm.kri" = "master"
    )
  )
  refs <- .normalize_default_refs(.parse_remote_refs(c(
    "Gilead-Public/gsm.core",
    "kri=Gilead-Public/gsm.kri",
    "Gilead-Public/gsm.mapping",
    "Gilead-Public/gsm.core#3"
  )))
  expect_equal(
    refs$install_ref,
    c(
      "Gilead-Public/gsm.core@dev",
      "kri=Gilead-Public/gsm.kri@master",
      "Gilead-Public/gsm.mapping",
      "Gilead-Public/gsm.core#3"
    )
  )
  expect_equal(refs$type, c("dev", "main", "default", "pr"))
})

test_that(".parse_description_text() extracts deps and remotes (#165)", {
  desc <- .parse_description_text(paste(
    "Package: a",
    "Depends: R (>= 4.1.0)",
    "Imports: cli,\n    gsm.core (>= 1.0.0)",
    "Suggests: testthat (>= 3.0.0), gsm.core (>= 1.2.0), x (>= 1.0-ab)",
    "Remotes: gsm.core=Gilead-Public/gsm.core@dev,\n    r-lib/cli",
    sep = "\n"
  ))
  expect_equal(desc$package, "a")
  expect_equal(.desc_deps(desc, .hard_dep_types), c("cli", "gsm.core"))
  expect_equal(.desc_deps(desc, "Suggests"), c("testthat", "gsm.core", "x"))
  expect_equal(
    desc$deps$version,
    c(NA, "1.0.0", "3.0.0", "1.2.0", "1.0-ab")
  )
  expect_equal(
    .min_versions(desc$deps),
    c(gsm.core = "1.2.0", testthat = "3.0.0")
  )
  expect_length(.min_versions(desc$deps[0, ]), 0)
  dir <- withr::local_tempdir()
  ref <- .requirements_ref(
    c("gsm.core", "r-lib/testthat", "cli"),
    .min_versions(desc$deps),
    fs::path(dir, "1")
  )
  expect_equal(ref, paste0("deps::", fs::path(dir, "1")))
  expect_equal(
    read.dcf(fs::path(dir, "1", "DESCRIPTION"), fields = "Imports")[[1]],
    "gsm.core (>= 1.2.0), testthat (>= 3.0.0)"
  )
  expect_equal(
    read.dcf(fs::path(dir, "1", "DESCRIPTION"), fields = "Remotes")[[1]],
    "r-lib/testthat"
  )
  expect_null(.requirements_ref("cli", .min_versions(desc$deps), dir))
  expect_equal(
    desc$remotes,
    c("gsm.core=Gilead-Public/gsm.core@dev", "r-lib/cli")
  )
})

test_that(".resolve_dep_types() mirrors pak's dependencies argument (#165)", {
  hard <- .hard_dep_types
  expect_equal(.resolve_dep_types(NA), list(direct = hard, indirect = hard))
  expect_equal(
    .resolve_dep_types(TRUE),
    list(direct = c(hard, "Suggests"), indirect = hard)
  )
  expect_equal(
    .resolve_dep_types(FALSE),
    list(direct = character(), indirect = character())
  )
  expect_equal(
    .resolve_dep_types("Imports"),
    list(direct = "Imports", indirect = hard)
  )
  expect_equal(
    .resolve_dep_types(c("hard", "Config/Needs/website")),
    list(direct = c(hard, "Config/Needs/website"), indirect = hard)
  )
  expect_equal(
    .resolve_dep_types(list(direct = "soft", indirect = "Suggests")),
    list(direct = c(hard, "Suggests", "Enhances"), indirect = "Suggests")
  )
  expect_error(
    .resolve_dep_types(list(direct = "hard")),
    class = "gsm.utils-error-pkg_dependencies"
  )
})

test_that(".parse_description_text() parses Config/Needs fields (#165)", {
  desc <- .parse_description_text(paste(
    "Package: a",
    "Imports: cli",
    "Config/Needs/website: r-lib/pkgdown, glue,",
    "    url::https://example.com/get?id=1",
    sep = "\n"
  ))
  website <- "Config/Needs/website"
  expect_equal(
    .desc_deps(desc, website),
    c("pkgdown", "glue", "url::https://example.com/get?id=1")
  )
  expect_equal(.desc_deps(desc, .hard_dep_types), "cli")
  expect_equal(.needs_refs(desc, website), "r-lib/pkgdown")
  expect_length(.needs_refs(desc, .hard_dep_types), 0)
  expect_length(.parse_description_text("Package: b")$needs$ref, 0)
})

test_that(".choose_gilead_winner() prefers higher tiers without warning (#165)", {
  cands <- candidate_rows(c(
    "Gilead-Public/gsm.core@main",
    "Gilead-Public/gsm.core@dev",
    "Gilead-Public/gsm.core@v1.0.0",
    "Gilead-Public/gsm.core#5"
  ))
  expect_no_warning(winner <- .choose_gilead_winner(cands))
  expect_equal(winner$ref, "Gilead-Public/gsm.core#5")
  expect_true(winner$conflict)
  expect_match(winner$alternatives, "gsm.core@main", fixed = TRUE)
  winner <- .choose_gilead_winner(cands[1:3, ])
  expect_equal(winner$ref, "Gilead-Public/gsm.core@v1.0.0")
  winner <- .choose_gilead_winner(cands[1:2, ])
  expect_equal(winner$ref, "Gilead-Public/gsm.core@dev")

  # Local specific refs always win, but local @dev isn't top tier.
  cands$is_local <- c(FALSE, TRUE, TRUE, FALSE)
  winner <- .choose_gilead_winner(cands)
  expect_equal(winner$ref, "Gilead-Public/gsm.core@v1.0.0")
  winner <- .choose_gilead_winner(cands[-3, ])
  expect_equal(winner$ref, "Gilead-Public/gsm.core#5")
})

test_that(".choose_gilead_winner() breaks ties with a warning (#165)", {
  cands <- candidate_rows(c(
    "Gilead-Public/gsm.core#5",
    "Gilead-Public/gsm.core#12",
    "Gilead-Public/gsm.core@dev"
  ))
  expect_warning(
    winner <- .choose_gilead_winner(cands),
    class = "gsm.utils-warning-pkg_conflict"
  )
  expect_equal(winner$ref, "Gilead-Public/gsm.core#12")

  cands <- candidate_rows(c(
    "Gilead-Public/gsm.core@branch-b",
    "Gilead-Public/gsm.core@branch-a"
  ))
  expect_snapshot(winner <- .choose_gilead_winner(cands))
  expect_equal(winner$ref, "Gilead-Public/gsm.core@branch-b")

  # Mixed top-tier ties keep the first reference, even if others are PRs.
  cands <- candidate_rows(
    c("Gilead-Public/gsm.core@my-fix", "Gilead-Public/gsm.core#12"),
    is_local = TRUE
  )
  expect_warning(
    winner <- .choose_gilead_winner(cands),
    class = "gsm.utils-warning-pkg_conflict"
  )
  expect_equal(winner$ref, "Gilead-Public/gsm.core@my-fix")
})

test_that(".choose_gilead_winner() dedupes and skips unavailable refs (#165)", {
  cands <- candidate_rows(
    c(
      "Gilead-Public/gsm.core#5",
      "Gilead-Public/gsm.core@dev",
      "Gilead-Public/gsm.core@dev"
    ),
    requested_by = c("a", "b", "c")
  )
  failed <- "Gilead-Public/gsm.core#5"
  expect_no_warning(winner <- .choose_gilead_winner(cands, failed = failed))
  expect_equal(winner$ref, "Gilead-Public/gsm.core@dev")
  expect_equal(winner$requested_by, "b, c")
  winner <- .choose_gilead_winner(cands[1, ], failed = failed)
  expect_equal(winner$ref, failed)

  # A default-branch ref keeps the higher tier of an identical explicit ref.
  cands <- candidate_rows(c(
    "Gilead-Public/gsm.core@master",
    "Gilead-Public/gsm.core@dev",
    "Gilead-Public/gsm.core@master"
  ))
  cands$type[[1]] <- "main"
  expect_no_warning(winner <- .choose_gilead_winner(cands))
  expect_equal(winner$ref, "Gilead-Public/gsm.core@master")

  # Identical refs don't inherit local priority from a default-branch request.
  cands <- candidate_rows(
    c(
      "Gilead-Public/gsm.core@master",
      "Gilead-Public/gsm.core#5",
      "Gilead-Public/gsm.core@master"
    ),
    is_local = c(TRUE, FALSE, FALSE)
  )
  cands$type[[1]] <- "main"
  expect_no_warning(winner <- .choose_gilead_winner(cands))
  expect_equal(winner$ref, "Gilead-Public/gsm.core#5")
})

test_that(".choose_gilead_winner() uses the most recent of @main/@*release (#165)", {
  cands <- candidate_rows(c(
    "Gilead-Public/gsm.core@main",
    "Gilead-Public/gsm.core@*release"
  ))
  local_fake_github(list())
  expect_equal(.choose_gilead_winner(cands)$ref, "Gilead-Public/gsm.core@main")

  local_fake_github(
    list(),
    dates = list(
      "Gilead-Public/gsm.core@main" = "2026-01-01",
      "Gilead-Public/gsm.core@*release" = "2026-02-01"
    )
  )
  expect_no_warning(winner <- .choose_gilead_winner(cands))
  expect_equal(winner$ref, "Gilead-Public/gsm.core@*release")
  expect_true(winner$conflict)
})

test_that(".order_gilead_installs() installs dependencies first (#165)", {
  expect_equal(
    .order_gilead_installs(
      c("c", "b", "a"),
      list(c = c("b", "cli"), b = "a", a = character())
    ),
    c("a", "b", "c")
  )
  expect_equal(
    .order_gilead_installs(c("x", "y"), list(x = "y", y = "x")),
    c("x", "y")
  )
})

test_that("pkg() installs local dev deps with Gilead-aware resolution (#165)", {
  dir <- local_pkg_dir(desc_text(
    "gsm.local",
    imports = c("cli", "gsm.reporting"),
    suggests = c("testthat", "gsm.core"),
    remotes = c(
      "Gilead-Public/gsm.reporting@dev",
      "Gilead-Public/gsm.core@my-fix"
    )
  ))
  local_fake_github(list(
    "Gilead-Public/gsm.reporting@dev" = desc_text(
      "gsm.reporting",
      imports = c("dplyr", "gsm.core", "gsm.mapping"),
      remotes = c(
        "Gilead-Public/gsm.core@dev",
        "Gilead-Public/gsm.mapping@dev",
        "tidyverse/dplyr"
      )
    ),
    "Gilead-Public/gsm.core@my-fix" = desc_text(
      "gsm.core",
      imports = "rlang (>= 1.1.0)",
      suggests = "cli (>= 99.0.0)"
    ),
    "Gilead-Public/gsm.core@dev" = desc_text(
      "gsm.core",
      imports = "rlang",
      remotes = "r-lib/rlang@old"
    ),
    "Gilead-Public/gsm.core#7" = desc_text("gsm.core"),
    "Gilead-Public/gsm.mapping@dev" = desc_text(
      "gsm.mapping",
      imports = "gsm.core",
      remotes = c("Gilead-Public/gsm.core#7", "Gilead-Public/gsm.local@dev")
    )
  ))
  pak_calls <- local_fake_pak(
    status = list("Gilead-Public/gsm.mapping@dev" = "current")
  )

  expect_snapshot(result <- pkg(root = dir, ask = FALSE))

  calls <- pak_calls$calls
  expect_setequal(
    calls[[1]]$pkg,
    c("cli", "testthat", "tidyverse/dplyr", "rlang")
  )
  expect_equal(calls[[1]]$requires, "rlang (>= 1.1.0)")
  expect_identical(calls[[1]]$dependencies, NA)
  expect_true(calls[[1]]$upgrade)
  expect_equal(
    purrr::map_chr(calls[-1], "pkg"),
    c(
      "Gilead-Public/gsm.core@my-fix",
      "Gilead-Public/gsm.mapping@dev",
      "Gilead-Public/gsm.reporting@dev"
    )
  )
  expect_true(all(purrr::map_lgl(calls[-1], ~ isFALSE(.x$dependencies))))
  expect_equal(result$conflict, c(TRUE, FALSE, FALSE))
  expect_equal(result$status, c("new", "current", "new"))
})

test_that("pkg() resolves Gilead deps of requested packages (#165)", {
  local_fake_github(list(
    "Gilead-Public/gsm.kri#4" = desc_text(
      "gsm.kri",
      imports = c("gsm.core", "purrr", "glue (>= 1.6.0)"),
      remotes = "Gilead-Public/gsm.core@dev"
    ),
    "Gilead-Public/gsm.core@dev" = desc_text("gsm.core", imports = "rlang")
  ))
  pak_calls <- local_fake_pak()

  result <- suppressMessages(pkg(
    c("Gilead-Public/gsm.kri#4", "glue"),
    dependencies = TRUE,
    ask = FALSE
  ))

  calls <- pak_calls$calls
  expect_equal(
    purrr::map(calls[1:2], "pkg"),
    list(c("purrr", "rlang"), "glue")
  )
  expect_equal(
    purrr::map(calls[1:2], "requires"),
    list("glue (>= 1.6.0)", NULL)
  )
  expect_equal(purrr::map(calls[1:2], "dependencies"), list(NA, TRUE))
  expect_false(calls[[1]]$upgrade)
  expect_equal(
    purrr::map_chr(calls[3:4], "pkg"),
    c("Gilead-Public/gsm.core@dev", "Gilead-Public/gsm.kri#4")
  )
  expect_equal(result$requested_by[[2]], "pkg() request")

  local_fake_pak(status = list("Gilead-Public/gsm.kri#4" = "error"))
  expect_snapshot(
    pkg("Gilead-Public/gsm.kri#4", ask = FALSE),
    error = TRUE
  )
  local_fake_pak(status = list(purrr = "error"))
  expect_snapshot(
    pkg("Gilead-Public/gsm.kri#4", ask = FALSE),
    error = TRUE
  )
})

test_that("pkg() installs local:: requests in dependency order (#165)", {
  dir <- local_core_fixture()
  pak_calls <- local_fake_pak()
  suppressMessages(pkg(paste0("local::", dir), ask = FALSE))
  expect_equal(
    purrr::map_chr(pak_calls$calls, "pkg"),
    c("Gilead-Public/gsm.core@dev", paste0("local::", dir))
  )

  other_dir <- local_pkg_dir(desc_text("foo", imports = "gsm.core"))
  pak_calls <- local_fake_pak()
  result <- suppressMessages(pkg(paste0("local::", other_dir), ask = FALSE))
  expect_equal(pak_calls$calls[[1]]$pkg, paste0("local::", other_dir))
  expect_length(pak_calls$calls, 1)
  expect_equal(nrow(result), 0)
})

test_that("pkg() warns and continues when a DESCRIPTION can't be fetched (#165)", {
  dir <- local_core_fixture()
  local_fake_github(list())
  pak_calls <- local_fake_pak()
  expect_warning(
    result <- suppressMessages(pkg(root = dir, ask = FALSE)),
    class = "gsm.utils-warning-pkg_fetch"
  )
  expect_equal(result$ref, "Gilead-Public/gsm.core@dev")
  expect_equal(pak_calls$calls[[1]]$pkg, "Gilead-Public/gsm.core@dev")
})

test_that("pkg() asks once before installing anything (#165)", {
  dir <- local_core_fixture()
  pak_calls <- local_fake_pak()
  prompts <- character()
  local_mocked_bindings(readline = function(prompt) {
    prompts <<- c(prompts, prompt)
    "n"
  })
  expect_snapshot(result <- pkg(root = dir, ask = TRUE))
  expect_equal(prompts, "? Do you want to continue (Y/n) ")
  expect_length(pak_calls$calls, 0)
  expect_equal(nrow(result), 0)
  expect_named(
    result,
    c("package", "ref", "requested_by", "conflict", "alternatives", "status")
  )

  answers <- c(" ", "Y", "yes")
  local_mocked_bindings(readline = function(prompt) {
    answer <- answers[[1]]
    answers <<- answers[-1]
    answer
  })
  withr::local_options(rlang_interactive = TRUE)
  for (i in 1:3) {
    pak_calls <- local_fake_pak()
    suppressMessages(pkg(root = dir))
    expect_equal(pak_calls$calls[[1]]$pkg, "Gilead-Public/gsm.core@dev")
  }
  expect_length(answers, 0)

  prompts <- character()
  local_mocked_bindings(readline = function(prompt) {
    prompts <<- c(prompts, prompt)
    "n"
  })
  local_dependencies_fixture()
  pak_calls <- local_fake_pak(status = list(rlang = "current"))
  expect_snapshot(
    pkg(
      c("Gilead-Public/gsm.core@dev", "glue", "cli"),
      dependencies = TRUE,
      ask = TRUE
    )
  )
  expect_length(pak_calls$calls, 0)
  expect_equal(
    purrr::map(pak_calls$plans, "dependencies"),
    list(NA, TRUE)
  )
  expect_snapshot(pkg("glue", ask = TRUE))
  expect_length(prompts, 2)

  pak_calls <- local_fake_pak(status = list(glue = "current"))
  suppressMessages(pkg("glue", ask = TRUE))
  expect_length(prompts, 2)
  expect_equal(pak_calls$calls[[1]]$pkg, "glue")
  expect_false(pak_calls$calls[[1]]$ask)

  expect_snapshot(
    .confirm_installs(list(), "Gilead-Public/gsm.core@a{b}", NULL, TRUE)
  )
})

test_that("pkg() requires gh, pak and a DESCRIPTION (#165)", {
  expect_error(pkg(root = withr::local_tempdir(), ask = FALSE), "DESCRIPTION")
  local_mocked_bindings(
    check_installed = function(pkg, ...) stop("needs ", toString(pkg)),
    .package = "rlang"
  )
  expect_error(pkg(ask = FALSE), "needs gh, pak")
})

test_that("pkg() respects dependencies for Remotes of requested packages (#165)", {
  local_dependencies_fixture()
  core <- "Gilead-Public/gsm.core@dev"

  pak_calls <- local_fake_pak()
  suppressMessages(pkg(core, ask = FALSE))
  expect_equal(purrr::map(pak_calls$calls, "pkg"), list("rlang", core))

  pak_calls <- local_fake_pak()
  suppressMessages(pkg(core, dependencies = FALSE, ask = FALSE))
  expect_equal(purrr::map(pak_calls$calls, "pkg"), list(core))

  pak_calls <- local_fake_pak()
  suppressMessages(pkg(core, dependencies = TRUE, ask = FALSE))
  calls <- pak_calls$calls
  expect_setequal(calls[[1]]$pkg, c("rlang", "r-lib/testthat"))
  expect_setequal(
    purrr::map_chr(calls[-1], "pkg"),
    c("Gilead-Public/gsm.mapping@dev", core)
  )

  # Indirect dependencies only count hard Remotes.
  pak_calls <- local_fake_pak()
  suppressMessages(
    pkg("Gilead-Public/gsm.kri@dev", dependencies = TRUE, ask = FALSE)
  )
  expect_equal(
    purrr::map(pak_calls$calls, "pkg"),
    list("rlang", core, "Gilead-Public/gsm.kri@dev")
  )

  # A winner replacing a requested ref uses the requested dependencies.
  pak_calls <- local_fake_pak()
  suppressMessages(pkg(
    c("Gilead-Public/gsm.kri@dev", "Gilead-Public/gsm.core@main"),
    dependencies = TRUE,
    ask = FALSE
  ))
  calls <- pak_calls$calls
  expect_setequal(calls[[1]]$pkg, c("rlang", "r-lib/testthat"))
  expect_setequal(
    purrr::map_chr(calls[-1], "pkg"),
    c("Gilead-Public/gsm.mapping@dev", core, "Gilead-Public/gsm.kri@dev")
  )
})

test_that("pkg() local mode respects dependencies for Remotes (#165)", {
  dir <- local_pkg_dir(desc_text(
    "gsm.local",
    imports = "gsm.core",
    suggests = "gsm.mapping",
    remotes = c("Gilead-Public/gsm.core@dev", "Gilead-Public/gsm.mapping@dev")
  ))
  local_dependencies_fixture()
  pak_calls <- local_fake_pak()

  result <- suppressMessages(pkg(root = dir, ask = FALSE))
  expect_setequal(result$package, c("gsm.core", "gsm.mapping"))

  result <- suppressMessages(pkg(root = dir, dependencies = NA, ask = FALSE))
  expect_equal(result$package, "gsm.core")

  pak_calls <- local_fake_pak()
  result <- suppressMessages(
    pkg(root = dir, dependencies = FALSE, ask = FALSE)
  )
  expect_equal(nrow(result), 0)
  expect_length(pak_calls$calls, 0)
})

test_that("pkg() follows Config/Needs fields when requested (#165)", {
  dir <- local_pkg_dir(desc_text(
    "gsm.local",
    imports = "cli",
    fields = c(
      "Config/Needs/website" = "Gilead-Public/gsm.kri@dev, r-lib/pkgdown, glue"
    )
  ))
  local_dependencies_fixture()
  core <- "Gilead-Public/gsm.core@dev"
  kri <- "Gilead-Public/gsm.kri@dev"

  pak_calls <- local_fake_pak()
  result <- suppressMessages(pkg(root = dir, ask = FALSE))
  expect_equal(nrow(result), 0)
  expect_equal(purrr::map(pak_calls$calls, "pkg"), list("cli"))

  pak_calls <- local_fake_pak()
  result <- suppressMessages(pkg(
    root = dir,
    dependencies = c("hard", "Config/Needs/website"),
    ask = FALSE
  ))
  expect_equal(result$package, c("gsm.core", "gsm.kri"))
  calls <- pak_calls$calls
  expect_setequal(calls[[1]]$pkg, c("cli", "r-lib/pkgdown", "glue", "rlang"))
  expect_identical(calls[[1]]$dependencies, NA)
  expect_equal(purrr::map(calls[-1], "pkg"), list(core, kri))
})

test_that("pkg() treats local:: requests with Gilead Config/Needs as Gilead (#165)", {
  dir <- local_pkg_dir(desc_text(
    "gsm.web",
    fields = c("Config/Needs/website" = "Gilead-Public/gsm.core@dev")
  ))
  local_dependencies_fixture()
  ref <- paste0("local::", dir)

  pak_calls <- local_fake_pak()
  result <- suppressMessages(pkg(ref, ask = FALSE))
  expect_equal(nrow(result), 0)
  expect_equal(purrr::map(pak_calls$calls, "pkg"), list(ref))

  pak_calls <- local_fake_pak()
  result <- suppressMessages(pkg(
    ref,
    dependencies = c("hard", "Config/Needs/website"),
    ask = FALSE
  ))
  expect_equal(result$package, "gsm.core")
  expect_equal(
    purrr::map(pak_calls$calls, "pkg"),
    list("rlang", "Gilead-Public/gsm.core@dev", ref)
  )
})

test_that("pkg() follows indirect dependency types (#165)", {
  local_dependencies_fixture()
  core <- "Gilead-Public/gsm.core@dev"
  kri <- "Gilead-Public/gsm.kri@dev"

  pak_calls <- local_fake_pak()
  result <- suppressMessages(pkg(
    kri,
    dependencies = list(direct = "hard", indirect = "all"),
    ask = FALSE
  ))
  expect_setequal(result$package, c("gsm.mapping", "gsm.core", "gsm.kri"))
  calls <- pak_calls$calls
  expect_setequal(calls[[1]]$pkg, c("rlang", "r-lib/testthat"))
  all_types <- c(.hard_dep_types, "Suggests", "Enhances")
  expect_equal(
    calls[[1]]$dependencies,
    list(direct = all_types, indirect = all_types)
  )

  pak_calls <- local_fake_pak()
  suppressMessages(pkg(c(core, "glue"), dependencies = FALSE, ask = FALSE))
  calls <- pak_calls$calls
  expect_equal(purrr::map(calls, "pkg"), list("glue", core))
  expect_false(calls[[1]]$dependencies)
})

test_that("pkg() keeps minimum versions when indirect types skip Imports (#165)", {
  dir <- local_pkg_dir(desc_text("a", imports = c("rlang (>= 1.1.0)", "cli")))
  local_fake_github(list())

  pak_calls <- local_fake_pak()
  suppressMessages(pkg(
    root = dir,
    dependencies = list(direct = "hard", indirect = "Suggests"),
    ask = FALSE
  ))
  calls <- pak_calls$calls
  expect_equal(purrr::map(calls, "pkg"), list("cli", character()))
  expect_equal(
    calls[[1]]$dependencies,
    list(direct = "Suggests", indirect = "Suggests")
  )
  expect_equal(calls[[2]]$requires, "rlang (>= 1.1.0)")
  expect_equal(
    calls[[2]]$dependencies,
    list(direct = "Imports", indirect = "Suggests")
  )
})

test_that("pkg() applies root non-Gilead Remotes to indirect dependencies (#165)", {
  dir <- local_pkg_dir(desc_text(
    "gsm.local",
    imports = "gsm.core",
    remotes = c("Gilead-Public/gsm.core@dev", "r-lib/rlang@fix", "r-lib/zzz")
  ))
  local_dependencies_fixture()
  pak_calls <- local_fake_pak()

  suppressMessages(pkg(root = dir, dependencies = NA, ask = FALSE))
  expect_equal(
    purrr::map(pak_calls$calls, "pkg"),
    list("r-lib/rlang@fix", "Gilead-Public/gsm.core@dev")
  )
})

test_that("pkg() installs the local package only if a dependency needs it (#165)", {
  dir <- local_circular_fixture()
  pak_calls <- local_fake_pak()

  expect_snapshot(
    result <- pkg(root = dir, ask = FALSE),
    transform = function(x) gsub(dir, "<root>", x, fixed = TRUE)
  )
  calls <- pak_calls$calls
  expect_setequal(calls[[1]]$pkg, c("cli", "dplyr"))
  expect_equal(
    purrr::map_chr(calls[-1], "pkg"),
    c(paste0("local::", dir), "Gilead-Public/gsm.datasim@dev")
  )
  expect_true(all(purrr::map_lgl(calls[-1], ~ isFALSE(.x$dependencies))))
  expect_equal(result$package, "gsm.datasim")

  min_version <- NULL
  local_mocked_bindings(.is_pkg_installed = function(package, lib, version) {
    min_version <<- version
    TRUE
  })
  pak_calls <- local_fake_pak()
  suppressMessages(pkg(root = dir, ask = FALSE))
  expect_equal(min_version, "1.5.0")
  expect_setequal(
    unlist(purrr::map(pak_calls$calls, "pkg")),
    c("cli", "dplyr", "Gilead-Public/gsm.datasim@dev")
  )
})

test_that(".is_pkg_installed() checks the minimum version (#165)", {
  lib <- withr::local_tempdir()
  fs::dir_create(fs::path(lib, "gsm.fake"))
  writeLines(
    c("Package: gsm.fake", "Version: 1.0.0"),
    fs::path(lib, "gsm.fake", "DESCRIPTION")
  )
  expect_true(.is_pkg_installed("gsm.fake", lib))
  expect_true(.is_pkg_installed("gsm.fake", lib, "1.0.0"))
  expect_false(.is_pkg_installed("gsm.fake", lib, "1.5.0"))
  expect_false(.is_pkg_installed("gsm.nope", lib))
})

test_that("pkg() ranks refs without @ by their default branch (#165)", {
  dir <- local_pkg_dir(desc_text(
    "gsm.local",
    imports = c("gsm.core", "gsm.mapping", "gsm.kri"),
    remotes = c(
      "Gilead-Public/gsm.core",
      "Gilead-Public/gsm.mapping",
      "Gilead-Public/gsm.kri@dev"
    )
  ))
  local_fake_github(
    list(
      "Gilead-Public/gsm.core@dev" = desc_text("gsm.core"),
      "Gilead-Public/gsm.mapping@main" = desc_text("gsm.mapping"),
      "Gilead-Public/gsm.mapping@dev" = desc_text("gsm.mapping"),
      "Gilead-Public/gsm.kri@dev" = desc_text(
        "gsm.kri",
        imports = c("gsm.core", "gsm.mapping"),
        remotes = c(
          "Gilead-Public/gsm.core@dev",
          "Gilead-Public/gsm.mapping@dev"
        )
      )
    ),
    branches = list(
      "Gilead-Public/gsm.core" = "dev",
      "Gilead-Public/gsm.mapping" = "main"
    )
  )
  local_fake_pak()

  expect_no_warning(
    result <- suppressMessages(pkg(root = dir, ask = FALSE))
  )
  result <- result[order(result$package), ]
  expect_equal(
    result$ref,
    c(
      "Gilead-Public/gsm.core@dev",
      "Gilead-Public/gsm.kri@dev",
      "Gilead-Public/gsm.mapping@dev"
    )
  )
  expect_equal(result$conflict, c(FALSE, FALSE, TRUE))
  expect_equal(
    result$requested_by[[1]],
    "gsm.local (local), Gilead-Public/gsm.kri@dev"
  )
  expect_equal(
    result$alternatives[[3]],
    "Gilead-Public/gsm.mapping@main (requested by gsm.local (local))"
  )
})

test_that("pkg() applies root Remotes to indirect Gilead dependencies (#165)", {
  local_fake_github(list(
    "Gilead-Public/gsm.kri@dev" = desc_text(
      "gsm.kri",
      imports = "gsm.core",
      remotes = "Gilead-Public/gsm.core@dev"
    ),
    "Gilead-Public/gsm.core@dev" = desc_text("gsm.core"),
    "Gilead-Public/gsm.core@my-fix" = desc_text("gsm.core")
  ))
  dir <- local_pkg_dir(desc_text(
    "gsm.local",
    imports = "gsm.kri",
    remotes = c(
      "Gilead-Public/gsm.kri@dev",
      "Gilead-Public/gsm.core@my-fix",
      "Gilead-Public/gsm.unused@x"
    )
  ))
  expected <- c("Gilead-Public/gsm.core@my-fix", "Gilead-Public/gsm.kri@dev")
  pak_calls <- local_fake_pak()
  expect_no_warning(result <- suppressMessages(pkg(root = dir, ask = FALSE)))
  expect_equal(result$ref, expected)
  expect_equal(purrr::map_chr(pak_calls$calls, "pkg"), expected)

  other <- local_pkg_dir(desc_text(
    "gsm.other",
    remotes = "Gilead-Public/gsm.core@my-fix"
  ))
  refs <- c("Gilead-Public/gsm.kri@dev", paste0("local::", other))
  for (pkgs in list(refs, rev(refs))) {
    local_fake_pak()
    result <- suppressMessages(pkg(pkgs, ask = FALSE))
    expect_equal(result$ref, expected)
  }
})

test_that("pkg() applies root Remotes to packages requested in pkg (#165)", {
  local_fake_github(list(
    "Gilead-Public/gsm.core@dev" = desc_text("gsm.core"),
    "Gilead-Public/gsm.core#5" = desc_text("gsm.core")
  ))
  other <- local_pkg_dir(desc_text(
    "gsm.other",
    remotes = "Gilead-Public/gsm.core#5"
  ))
  refs <- c(paste0("local::", other), "Gilead-Public/gsm.core@dev")
  for (pkgs in list(refs, rev(refs))) {
    local_fake_pak()
    result <- suppressMessages(pkg(pkgs, ask = FALSE))
    expect_equal(
      result$ref[result$package == "gsm.core"],
      "Gilead-Public/gsm.core#5"
    )
  }
})

test_that("pkg() breaks ties between root Remotes in pkg order (#165)", {
  local_fake_github(list(
    "Gilead-Public/gsm.core@v1" = desc_text("gsm.core"),
    "Gilead-Public/gsm.core@v2" = desc_text("gsm.core")
  ))
  pin <- local_pkg_dir(desc_text(
    "gsm.pin",
    remotes = "Gilead-Public/gsm.core@v1"
  ))
  dep <- local_pkg_dir(desc_text(
    "gsm.dep",
    imports = "gsm.core",
    remotes = "Gilead-Public/gsm.core@v2"
  ))
  refs <- paste0("local::", c(pin, dep))
  for (pkgs in list(refs, rev(refs))) {
    local_fake_pak()
    expect_warning(
      result <- suppressMessages(pkg(pkgs, ask = FALSE)),
      class = "gsm.utils-warning-pkg_conflict"
    )
    expected <- if (pkgs[[1]] == refs[[1]]) "@v1" else "@v2"
    expect_equal(result$ref, paste0("Gilead-Public/gsm.core", expected))
  }
})

test_that("pkg() follows dependency types regardless of pkg order (#165)", {
  local_fake_github(list(
    "Gilead-Public/gsm.kri@dev" = desc_text(
      "gsm.kri",
      imports = "gsm.core",
      remotes = "Gilead-Public/gsm.core@dev"
    ),
    "Gilead-Public/gsm.core@dev" = desc_text(
      "gsm.core",
      imports = "cli",
      suggests = "testthat"
    )
  ))
  refs <- c("Gilead-Public/gsm.kri@dev", "Gilead-Public/gsm.core@dev")
  for (pkgs in list(refs, rev(refs))) {
    pak_calls <- local_fake_pak()
    suppressMessages(pkg(
      pkgs,
      dependencies = list(
        direct = "Imports",
        indirect = c("Imports", "Suggests")
      ),
      ask = FALSE
    ))
    expect_setequal(pak_calls$calls[[1]]$pkg, c("cli", "testthat"))
  }

  pak_calls <- local_fake_pak()
  suppressMessages(pkg(
    refs[[2]],
    dependencies = list(
      direct = "Imports",
      indirect = c("Imports", "Suggests")
    ),
    ask = FALSE
  ))
  expect_equal(pak_calls$calls[[1]]$pkg, "cli")
})
