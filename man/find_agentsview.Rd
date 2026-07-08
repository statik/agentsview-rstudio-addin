\name{find_agentsview}
\alias{find_agentsview}
\title{Locate the agentsview executable}
\usage{
find_agentsview()
}
\value{
The path to the executable as a length-one character vector, or \code{NULL}
if it cannot be found.
}
\description{
Looks for the AgentsView CLI, first honouring the \code{AGENTSVIEW_BIN}
environment variable, then the \code{PATH}, then a handful of common
install locations (RStudio's \code{PATH} often omits user-level bin
directories).
}
