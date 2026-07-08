restore_agentsview_bin <- function() {
  old <- Sys.getenv("AGENTSVIEW_BIN", unset = NA)
  function() {
    if (is.na(old)) {
      Sys.unsetenv("AGENTSVIEW_BIN")
    } else {
      Sys.setenv(AGENTSVIEW_BIN = old)
    }
  }
}

test_that("find_agentsview honours AGENTSVIEW_BIN", {
  restore <- restore_agentsview_bin()
  on.exit(restore(), add = TRUE)

  stub <- tempfile(fileext = ".bin")
  file.create(stub)
  Sys.setenv(AGENTSVIEW_BIN = stub)
  expect_equal(find_agentsview(), normalizePath(stub))
})

test_that("find_agentsview warns and falls back when AGENTSVIEW_BIN is stale", {
  restore <- restore_agentsview_bin()
  on.exit(restore(), add = TRUE)

  Sys.setenv(AGENTSVIEW_BIN = file.path(tempdir(), "no-such-agentsview"))
  expect_warning(result <- find_agentsview(), "AGENTSVIEW_BIN")
  # The fallback result depends on the host machine: either a real install
  # found on the PATH / common locations, or NULL.
  expect_true(is.null(result) || (is.character(result) && nzchar(result)))
})
