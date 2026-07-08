\name{agentsview_addin}
\alias{agentsview_addin}
\title{AgentsView status panel addin}
\usage{
agentsview_addin()
}
\value{
The last fetched status line (a list, see
\code{\link{agentsview_statusline}}), invisibly, when the gadget is closed.
}
\description{
Opens a small dashboard in the RStudio Viewer pane showing today's AI
coding agent spend, as reported by \code{agentsview usage statusline}. The
panel auto-refreshes on a configurable interval and supports the CLI's
\code{--agent}, \code{--offline} and \code{--no-sync} options.
}
\details{
Registered as the "AgentsView Status" addin. Note that, like all Shiny
gadgets, it occupies the R console while open; press Close (or Escape) to
return to the console, or use the "AgentsView Status (console)" addin for a
one-shot readout.
}
