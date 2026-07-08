\name{agentsview_status}
\alias{agentsview_status}
\title{Print the AgentsView status line to the console}
\usage{
agentsview_status(
  agent = NULL,
  offline = FALSE,
  no_sync = FALSE,
  bin = find_agentsview()
)
}
\arguments{
\item{agent}{Optional agent name to filter by (e.g. \code{"claude"},
\code{"codex"}). \code{NULL} or \code{""} reports across all agents.}

\item{offline}{If \code{TRUE}, pass \code{--offline} (use fallback pricing
only).}

\item{no_sync}{If \code{TRUE}, pass \code{--no-sync} (skip the on-demand
sync before querying; faster, but may return slightly stale numbers).}

\item{bin}{Path to the agentsview executable. Defaults to
\code{\link{find_agentsview}()}.}
}
\value{
The parsed status line, invisibly.
}
\description{
A lightweight, non-blocking alternative to the Viewer pane addin: runs the
CLI once and prints the status line. Registered as the
"AgentsView Status (console)" addin.
}
