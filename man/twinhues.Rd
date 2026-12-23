\name{twinhues}
\alias{twinhues}
\title{Which groups of a plot look the same to colour blind people?}
\usage{
twinhues(x = ggplot2::last_plot(), limit = 10)
}
\arguments{
\item{x}{a ggplot, or a vector of colours, with names if they have some}
\item{limit}{colours closer than this are hard to tell apart (CIEDE2000)}
}
\value{
A list of class \code{twinhues}. \code{ok} is \code{TRUE} if everybody can tell
the groups apart in colour. \code{pairs} is a table with all pairs that are
close, for whom, how close, and what else tells them apart.
}
\description{
Looks at the finished plot: the colours after all scales and transparency, and
whether shape, line type, place or panel tell the groups apart as well.
}
\examples{
library(ggplot2)
twinhues(ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Species)) + geom_point())
twinhues(c(good = "#4daf4a", bad = "#e41a1c"))
}
