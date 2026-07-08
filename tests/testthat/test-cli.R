test_that("parse_statusline handles the plain form", {
  parsed <- parse_statusline("$4.06 today")
  expect_equal(parsed$cost, "$4.06")
  expect_null(parsed$agent)
  expect_equal(parsed$raw, "$4.06 today")
})

test_that("parse_statusline handles the agent-filtered form", {
  parsed <- parse_statusline("$0.42 today (claude)")
  expect_equal(parsed$cost, "$0.42")
  expect_equal(parsed$agent, "claude")
})

test_that("parse_statusline handles the sub-cent form", {
  parsed <- parse_statusline("<$0.01 today")
  expect_equal(parsed$cost, "<$0.01")
  expect_null(parsed$agent)
})

test_that("parse_statusline trims surrounding whitespace", {
  parsed <- parse_statusline("  $1.00 today (codex)\n")
  expect_equal(parsed$cost, "$1.00")
  expect_equal(parsed$agent, "codex")
})

test_that("parse_statusline rejects non-statusline input", {
  expect_null(parse_statusline("syncing sessions..."))
  expect_null(parse_statusline("error: no database found"))
  expect_null(parse_statusline(""))
  expect_null(parse_statusline(NA_character_))
  expect_null(parse_statusline(NULL))
  expect_null(parse_statusline(c("$1.00 today", "$2.00 today")))
})

test_that("build_statusline_args assembles flags correctly", {
  build <- agentsviewr:::build_statusline_args
  expect_equal(build(), c("usage", "statusline"))
  expect_equal(build(agent = "claude"),
               c("usage", "statusline", "--agent", "claude"))
  expect_equal(build(agent = ""), c("usage", "statusline"))
  expect_equal(build(agent = "  "), c("usage", "statusline"))
  expect_equal(build(offline = TRUE, no_sync = TRUE),
               c("usage", "statusline", "--offline", "--no-sync"))
  expect_equal(build(agent = "claude-code", offline = TRUE),
               c("usage", "statusline", "--agent", "claude-code",
                 "--offline"))
})

test_that("build_statusline_args rejects unsafe agent names", {
  build <- agentsviewr:::build_statusline_args
  expect_error(build(agent = "claude; rm -rf /"), "letters, digits")
  expect_error(build(agent = "a b"), "letters, digits")
})

test_that("agentsview_statusline errors clearly when the CLI is missing", {
  expect_error(agentsview_statusline(bin = NULL), "agentsview CLI not found")
})

test_that("agentsview_statusline parses output from a stub CLI", {
  skip_on_os("windows")
  stub <- tempfile(fileext = ".sh")
  writeLines(c("#!/bin/sh",
               "echo 'syncing 3 sessions...' >&2",
               "echo '$12.34 today (claude)'"), stub)
  Sys.chmod(stub, "0755")

  result <- agentsview_statusline(bin = stub)
  expect_equal(result$cost, "$12.34")
  expect_equal(result$agent, "claude")
  expect_s3_class(result$fetched_at, "POSIXct")
})

test_that("agentsview_statusline surfaces CLI failures", {
  skip_on_os("windows")
  stub <- tempfile(fileext = ".sh")
  writeLines(c("#!/bin/sh",
               "echo 'error: no database found' >&2",
               "exit 1"), stub)
  Sys.chmod(stub, "0755")

  expect_error(agentsview_statusline(bin = stub), "exited with status 1")
})
