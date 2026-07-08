# Helpers for invoking the AgentsView CLI and parsing its status line output.
#
# The status line comes from `agentsview usage statusline`, which prints a
# single line of the form:
#
#   $4.06 today
#   $4.06 today (claude)
#   <$0.01 today
#
# where the parenthesised suffix is present when an `--agent` filter is used.

#' Locate the agentsview executable
#'
#' Looks for the AgentsView CLI, first honouring the `AGENTSVIEW_BIN`
#' environment variable, then the `PATH`, then a handful of common install
#' locations (RStudio's `PATH` often omits user-level bin directories).
#'
#' @return The path to the executable as a length-one character vector, or
#'   `NULL` if it cannot be found.
#' @export
find_agentsview <- function() {
  override <- Sys.getenv("AGENTSVIEW_BIN", unset = "")
  if (nzchar(override)) {
    if (file.exists(override)) {
      return(normalizePath(override))
    }
    warning("AGENTSVIEW_BIN is set to '", override,
            "' but no file exists there; falling back to PATH lookup.",
            call. = FALSE)
  }

  hit <- Sys.which("agentsview")
  if (nzchar(hit)) {
    return(unname(hit))
  }

  candidates <- path.expand(c(
    "~/.local/bin/agentsview",
    "/usr/local/bin/agentsview",
    "/opt/homebrew/bin/agentsview"
  ))
  for (candidate in candidates) {
    if (file.exists(candidate)) {
      return(candidate)
    }
  }

  NULL
}

#' Parse one line of `agentsview usage statusline` output
#'
#' @param line A single character string, e.g. `"$4.06 today (claude)"`.
#' @return A list with elements `cost` (character, e.g. `"$4.06"` or
#'   `"<$0.01"`), `agent` (character or `NULL` when no agent filter was
#'   applied), and `raw` (the trimmed input line). Returns `NULL` if the line
#'   does not look like a status line.
#' @export
parse_statusline <- function(line) {
  if (!is.character(line) || length(line) != 1L || is.na(line)) {
    return(NULL)
  }
  line <- trimws(line)
  match <- regmatches(
    line,
    regexec("^(<?\\$[0-9]+(?:\\.[0-9]+)?) today(?: \\((.+)\\))?$", line)
  )[[1]]
  if (length(match) == 0L) {
    return(NULL)
  }
  agent <- if (length(match) >= 3L && nzchar(match[3L])) match[3L] else NULL
  list(cost = match[2L], agent = agent, raw = line)
}

# Build the argument vector for `agentsview usage statusline`. The agent
# filter is restricted to plain token characters because system2() does not
# quote arguments for the shell.
build_statusline_args <- function(agent = NULL, offline = FALSE,
                                  no_sync = FALSE) {
  args <- c("usage", "statusline")
  if (!is.null(agent)) {
    agent <- trimws(agent)
    if (nzchar(agent)) {
      if (!grepl("^[A-Za-z0-9._-]+$", agent)) {
        stop("`agent` must contain only letters, digits, '.', '_' or '-', ",
             "got: ", agent, call. = FALSE)
      }
      args <- c(args, "--agent", agent)
    }
  }
  if (isTRUE(offline)) {
    args <- c(args, "--offline")
  }
  if (isTRUE(no_sync)) {
    args <- c(args, "--no-sync")
  }
  args
}

#' Run `agentsview usage statusline` and parse the result
#'
#' Invokes the AgentsView CLI to get today's cost summary and parses the
#' status line it prints.
#'
#' @param agent Optional agent name to filter by (e.g. `"claude"`,
#'   `"codex"`). `NULL` or `""` reports across all agents.
#' @param offline If `TRUE`, pass `--offline` (use fallback pricing only).
#' @param no_sync If `TRUE`, pass `--no-sync` (skip the on-demand sync before
#'   querying; faster, but may return slightly stale numbers).
#' @param bin Path to the agentsview executable. Defaults to
#'   [find_agentsview()].
#' @return A list with elements `cost`, `agent`, `raw` (see
#'   [parse_statusline()]) and `fetched_at` (a `POSIXct` timestamp).
#' @export
agentsview_statusline <- function(agent = NULL, offline = FALSE,
                                  no_sync = FALSE, bin = find_agentsview()) {
  if (is.null(bin)) {
    stop("agentsview CLI not found. Install it with\n",
         "  curl -fsSL https://agentsview.io/install.sh | bash\n",
         "or set the AGENTSVIEW_BIN environment variable to its location.",
         call. = FALSE)
  }

  output <- suppressWarnings(
    system2(bin, build_statusline_args(agent, offline, no_sync),
            stdout = TRUE, stderr = TRUE)
  )
  status <- attr(output, "status")
  if (!is.null(status) && status != 0L) {
    stop("agentsview exited with status ", status, ":\n",
         paste(output, collapse = "\n"), call. = FALSE)
  }

  # The CLI may emit sync progress ahead of the status line, so scan from the
  # last line backwards for the first line that parses.
  parsed <- NULL
  for (line in rev(output)) {
    parsed <- parse_statusline(line)
    if (!is.null(parsed)) {
      break
    }
  }
  if (is.null(parsed)) {
    stop("could not parse agentsview statusline output:\n",
         paste(output, collapse = "\n"), call. = FALSE)
  }

  parsed$fetched_at <- Sys.time()
  parsed
}

#' Print the AgentsView status line to the console
#'
#' A lightweight, non-blocking alternative to the Viewer pane addin: runs the
#' CLI once and prints the status line. Registered as the
#' "AgentsView Status (console)" addin.
#'
#' @inheritParams agentsview_statusline
#' @return The parsed status line, invisibly.
#' @export
agentsview_status <- function(agent = NULL, offline = FALSE, no_sync = FALSE,
                              bin = find_agentsview()) {
  result <- agentsview_statusline(agent = agent, offline = offline,
                                  no_sync = no_sync, bin = bin)
  cat(result$raw, "\n", sep = "")
  invisible(result)
}
