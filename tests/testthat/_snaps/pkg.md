# .choose_gilead_winner() breaks ties with a warning (#165)

    Code
      winner <- .choose_gilead_winner(cands)
    Condition
      Warning:
      Conflicting references requested for gsm.core.
      * "Gilead-Public/gsm.core@branch-b" (requested by x)
      * "Gilead-Public/gsm.core@branch-a" (requested by x)
      i Using "Gilead-Public/gsm.core@branch-b".

# pkg() installs local dev deps with Gilead-aware resolution (#165)

    Code
      result <- pkg(root = dir, ask = FALSE)
    Message
      v pak installed "cli", "testthat", "tidyverse/dplyr", and "rlang".
      ! gsm.core: installed "Gilead-Public/gsm.core@my-fix" (requested by gsm.local (local)). Also requested: Gilead-Public/gsm.core@dev (requested by Gilead-Public/gsm.reporting@dev); Gilead-Public/gsm.core#7 (requested by Gilead-Public/gsm.mapping@dev).
      v gsm.mapping: "Gilead-Public/gsm.mapping@dev" is already up to date (requested by Gilead-Public/gsm.reporting@dev).
      v gsm.reporting: installed "Gilead-Public/gsm.reporting@dev" (requested by gsm.local (local)).

# pkg() resolves Gilead deps of requested packages (#165)

    Code
      pkg("Gilead-Public/gsm.kri#4", ask = FALSE)
    Message
      v pak installed "purrr", "glue", and "rlang".
    Condition
      Error:
      ! Can't install "Gilead-Public/gsm.kri#4".
      v Already installed: "Gilead-Public/gsm.core@dev".
      x Not installed: "Gilead-Public/gsm.kri#4".
      Caused by error in `pak::pkg_install()`:
      ! Failed to build.

---

    Code
      pkg("Gilead-Public/gsm.kri#4", ask = FALSE)
    Condition
      Error:
      ! Can't install non-Gilead packages.
      x Not installed: "Gilead-Public/gsm.core@dev" and "Gilead-Public/gsm.kri#4".
      Caused by error in `pak::pkg_install()`:
      ! Failed to build.

# pkg() asks once before installing anything (#165)

    Code
      result <- pkg(root = dir, ask = TRUE)
    Message
      Will install this 1 gsm package:
      * Gilead-Public/gsm.core@dev
      x Installation cancelled.

---

    Code
      pkg(c("Gilead-Public/gsm.core@dev", "glue", "cli"), dependencies = TRUE, ask = TRUE)
    Message
      Will install 3 non-Gilead dependencies and these 2 gsm packages:
      * Gilead-Public/gsm.core@dev
      * Gilead-Public/gsm.mapping@dev
      x Installation cancelled.

---

    Code
      pkg("glue", ask = TRUE)
    Message
      Will install 1 non-Gilead dependency.
      x Installation cancelled.

---

    Code
      .confirm_installs(list(), "Gilead-Public/gsm.core@a{b}", NULL, TRUE)
    Message
      Will install this 1 gsm package:
      * Gilead-Public/gsm.core@a{b}
      x Installation cancelled.
    Output
      [1] FALSE

# pkg() installs the local package only if a dependency needs it (#165)

    Code
      result <- pkg(root = dir, ask = FALSE)
    Message
      v pak installed "cli" and "dplyr".
      i Installed local gsm.local without dependencies because gsm.datasim depends on it.
      v gsm.datasim: installed "Gilead-Public/gsm.datasim@dev" (requested by gsm.local (local)).

