\name{parse_statusline}
\alias{parse_statusline}
\title{Parse one line of \code{agentsview usage statusline} output}
\usage{
parse_statusline(line)
}
\arguments{
\item{line}{A single character string, e.g. \code{"$4.06 today (claude)"}.}
}
\value{
A list with elements \code{cost} (character, e.g. \code{"$4.06"} or
\code{"<$0.01"}), \code{agent} (character or \code{NULL} when no agent
filter was applied), and \code{raw} (the trimmed input line). Returns
\code{NULL} if the line does not look like a status line.
}
\description{
Parses the single-line output of \code{agentsview usage statusline}.
}
