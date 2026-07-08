\name{agentsview_statusline}
\alias{agentsview_statusline}
\title{Run \code{agentsview usage statusline} and parse the result}
\usage{
agentsview_statusline(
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
A list with elements \code{cost}, \code{agent}, \code{raw} (see
\code{\link{parse_statusline}}) and \code{fetched_at} (a \code{POSIXct}
timestamp).
}
\description{
Invokes the AgentsView CLI to get today's cost summary and parses the
status line it prints.
}
