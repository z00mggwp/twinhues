#' The same plot, as somebody else sees it
#' @noRd
see_as <- function(plot = ggplot2::last_plot(), eyes = c("normal", "deutan", "protan", "grey")) {
  eyes <- match.arg(eyes, names(eye_names), several.ok = TRUE)
  grob <- ggplot2::ggplotGrob(plot)
  structure(list(grobs = lapply(stats::setNames(eyes, eyes), function(eye) recolour(grob, eye))), class = "twinhues_view")
}

recolour <- function(grob, eye) {
  change <- function(gp) {
    for (name in intersect(c("col", "fill"), names(gp))) {
      if (is.character(gp[[name]])) gp[[name]] <- seen_by(gp[[name]], eye)
    }
    gp
  }
  if (!is.null(grob$gp)) grob$gp <- change(grob$gp)
  if (inherits(grob, "rastergrob")) {
    raster <- as.matrix(grob$raster)
    raster[] <- seen_by(as.vector(raster), eye)
    grob$raster <- grDevices::as.raster(raster)
  }
  if (length(grob$children)) for (i in seq_along(grob$children)) grob$children[[i]] <- recolour(grob$children[[i]], eye)
  if (inherits(grob, "gtable")) grob$grobs <- lapply(grob$grobs, recolour, eye = eye)
  grob
}

print.twinhues_view <- function(x, ...) {
  n <- length(x$grobs)
  columns <- ceiling(sqrt(n))
  rows <- ceiling(n / columns)
  short <- c(normal = "Everyone else", deutan = "Deuteranopia", protan = "Protanopia", tritan = "Tritanopia", grey = "Black and white")
  grid::grid.newpage()
  grid::pushViewport(grid::viewport(layout = grid::grid.layout(rows, columns)))
  for (i in seq_len(n)) {
    grid::pushViewport(grid::viewport(layout.pos.row = (i - 1) %/% columns + 1, layout.pos.col = (i - 1) %% columns + 1))
    grid::grid.text(short[[names(x$grobs)[i]]], x = grid::unit(4, "mm"), y = grid::unit(1, "npc") - grid::unit(4, "mm"),
                    just = c("left", "centre"), gp = grid::gpar(fontface = "bold", fontsize = 12))
    grid::pushViewport(grid::viewport(y = 0, height = grid::unit(1, "npc") - grid::unit(8, "mm"), just = "bottom"))
    grid::grid.draw(x$grobs[[i]])
    grid::popViewport(2)
  }
  grid::popViewport()
  invisible(x)
}
