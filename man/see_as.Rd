\name{see_as}
\alias{see_as}
\title{The same plot, as somebody else sees it}
\usage{
see_as(plot = ggplot2::last_plot(), eyes = c("normal", "deutan", "protan", "grey"))
}
\arguments{
\item{plot}{a ggplot}
\item{eyes}{one or more of \code{"normal"}, \code{"deutan"}, \code{"protan"}, \code{"tritan"} and \code{"grey"}}
}
\value{
An object that draws the plots next to each other when it is printed.
}
\description{
Draws the plot once for each kind of colour vision.
}
\examples{
library(ggplot2)
see_as(ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Species)) + geom_point())
}
