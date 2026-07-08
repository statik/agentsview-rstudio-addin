# agentsviewr — AgentsView status line in RStudio

[![R-CMD-check](https://github.com/statik/agentsview-rstudio-addin/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/statik/agentsview-rstudio-addin/actions/workflows/R-CMD-check.yaml)
[![tests](https://github.com/statik/agentsview-rstudio-addin/actions/workflows/test.yaml/badge.svg)](https://github.com/statik/agentsview-rstudio-addin/actions/workflows/test.yaml)

An RStudio addin that surfaces the [AgentsView](https://github.com/kenn-io/agentsview)
CLI status line — your AI coding agent spend for today — inside the RStudio IDE.

AgentsView's `agentsview usage statusline` command prints a one-line cost
summary intended for shell prompts and status bars, e.g.:

```
$4.06 today (claude)
```

This package runs that command for you, parses the result, and shows it as a
live, auto-refreshing panel in the RStudio Viewer pane.

## Prerequisites

Install the AgentsView CLI (one binary, everything local):

```sh
curl -fsSL https://agentsview.io/install.sh | bash
```

Verify it works from a terminal:

```sh
agentsview usage statusline
```

If the binary is somewhere RStudio's `PATH` can't see, set the
`AGENTSVIEW_BIN` environment variable (e.g. in `~/.Renviron`) to its full
path.

## Installation

```r
# install.packages("remotes")
remotes::install_github("statik/agentsview-rstudio-addin")
```

## Usage

### Addins

After installing, two entries appear in RStudio under **Addins**:

- **AgentsView Status** — opens a panel in the Viewer pane showing today's
  spend, with:
  - auto-refresh (off / 15 s / 30 s / 1 min / 5 min, default 1 min),
  - an agent filter (`--agent`, e.g. `claude`, `codex`),
  - a "skip on-demand sync" toggle (`--no-sync`) for faster, possibly
    slightly stale reads,
  - an offline-pricing toggle (`--offline`).

  Like all Shiny gadgets it occupies the R console while open; press
  **Close** (or Escape) to get the console back.

- **AgentsView Status (console)** — prints the status line to the R console
  once and returns immediately. Handy when you just want a quick number
  without giving up the console.

### From R

The underlying helpers are exported too:

```r
library(agentsviewr)

agentsview_status()                      # prints e.g. "$4.06 today"
res <- agentsview_statusline("claude")   # parsed: list(cost, agent, raw, fetched_at)
res$cost
#> [1] "$4.06"
```

## How it works

The addin shells out to `agentsview usage statusline` (locating the binary
via `AGENTSVIEW_BIN`, then `PATH`, then common install directories), scans
the output for the status line, and parses it with
`parse_statusline()`. All data stays local — the CLI reads your agents'
session logs into a local SQLite database and never needs an account.

## Development

```r
devtools::test()      # run the test suite
devtools::check()     # R CMD check
```

CI runs on every push and pull request:

- **tests** (`.github/workflows/test.yaml`) — the testthat suite via
  `testthat::test_local()` on Linux, macOS and Windows.
- **R-CMD-check** (`.github/workflows/R-CMD-check.yaml`) — full
  `R CMD check` (which also runs the tests) on Linux.

## License

MIT
