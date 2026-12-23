#' Which groups of a plot look the same to colour blind people?
#'
#' @param x a ggplot, or named colours
#' @param limit colours closer than this (CIEDE2000) are hard to tell apart
#' @return a list of class `twinhues` with `ok` and the table `pairs`
#' @noRd
twinhues <- function(x = ggplot2::last_plot(), limit = 10) {
  if (is.character(x)) {
    if (is.null(names(x))) names(x) <- x
    sets <- list(list(aesthetic = "colour", colours = x, helped = NULL))
  } else if (ggplot2::is.ggplot(x)) {
    sets <- colours_of(x)
  } else {
    stop("twinhues() takes a ggplot or a vector of colours", call. = FALSE)
  }
  pairs <- do.call(rbind, lapply(sets, compare, limit = limit))
  if (is.null(pairs)) pairs <- compare(list(aesthetic = "colour", colours = c(a = "black"), helped = NULL), limit)
  result <- list(pairs = pairs, ok = !any(pairs$help == "" & pairs$eye != "grey"), sets = sets, limit = limit)
  class(result) <- "twinhues"
  result
}

compare <- function(set, limit) {
  found <- data.frame(aesthetic = character(), a = character(), b = character(), eye = character(), distance = numeric(), help = character())
  n <- length(set$colours)
  if (n < 2) return(found)
  for (eye in names(eye_names)) {
    d <- distances(seen_by(set$colours, eye))
    for (i in seq_len(n - 1)) for (j in (i + 1):n) {
      near <- max(d[i, j], d[j, i])
      if (near < limit) {
        found[nrow(found) + 1, ] <- list(set$aesthetic, names(set$colours)[i], names(set$colours)[j], eye, near,
                                         if (is.null(set$helped)) "" else set$helped[i, j])
      }
    }
  }
  found
}

#' The groups of a plot and their colours, one set for each legend
#' @noRd
colours_of <- function(plot) {
  built <- ggplot2::ggplot_build(plot)
  scales <- built$plot$scales
  theme <- ggplot2::theme_get() + built$plot$theme
  panel <- ggplot2::calc_element("panel.background", theme)
  background <- if (is.null(panel$fill) || is.na(panel$fill)) "white" else panel$fill
  layers <- built$data
  sets <- list()
  for (aesthetic in c("colour", "fill")) {
    scale <- scales$get_scales(aesthetic)
    if (is.null(scale) || !scale$is_discrete()) next
    limits <- scale$get_limits()
    limits <- limits[!is.na(limits)]
    if (length(limits) < 2) next
    colours <- as.character(scale$map(limits))
    keep <- !is.na(colours) & colours != "transparent"
    colours <- colours[keep]
    labels <- as.character(limits)[keep]
    if (length(colours) < 2) next
    using <- Filter(function(d) !is.null(d[[aesthetic]]) && any(d[[aesthetic]] %in% colours), layers)
    # The strongest layer decides, usually it is the one with the points or lines
    alpha <- vapply(colours, function(one) {
      a <- unlist(lapply(using, function(d) d$alpha[d[[aesthetic]] %in% one]))
      if (length(a) == 0 || anyNA(a)) 1 else max(a)
    }, numeric(1))
    names(colours) <- labels
    shown <- on_background(colours, alpha, background)
    names(shown) <- labels
    sets[[length(sets) + 1]] <- list(aesthetic = aesthetic, colours = shown, original = colours,
                                     helped = helped(using, aesthetic, colours, scales))
  }
  sets
}

#' What tells two groups apart besides the colour?
#' @noRd
helped <- function(layers, aesthetic, colours, scales) {
  n <- length(colours)
  answer <- matrix("", n, n)
  axis <- function(name) {
    scale <- scales$get_scales(name)
    !is.null(scale) && scale$is_discrete()
  }
  ways <- list(
    shape = function(d) d$shape,
    "line type" = function(d) d$linetype,
    # Bars next to each other at the same place are not told apart by the axis
    "place on the x axis" = function(d) if (axis("x") && !is.null(d$x)) round(as.numeric(d$x)),
    "place on the y axis" = function(d) if (axis("y") && !is.null(d$y)) round(as.numeric(d$y)),
    panel = function(d) d$PANEL
  )
  for (i in seq_len(n)) for (j in seq_len(n)) {
    if (i == j || colours[i] == colours[j]) next
    for (way in names(ways)) {
      # It has to help in every layer that shows both
      results <- unlist(lapply(layers, function(d) {
        values <- ways[[way]](d)
        first <- d[[aesthetic]] %in% colours[i]
        second <- d[[aesthetic]] %in% colours[j]
        if (!any(first) || !any(second)) return(NULL)
        !is.null(values) && !any(as.character(values[first]) %in% as.character(values[second]))
      }))
      if (length(results) && all(results)) {
        answer[i, j] <- way
        break
      }
    }
  }
  answer
}

okabe_ito <- c("#0072B2", "#E69F00", "#009E73", "#CC79A7", "#56B4E9", "#D55E00", "#F0E442", "#000000")

#' Colours that work for this many groups, or NULL. They were tried out
#' @noRd
better <- function(n, limit) {
  ways <- list(okabe_ito, grDevices::palette.colors(palette = "Tableau 10"), grDevices::hcl.colors(n, "viridis"))
  for (colours in ways) {
    if (length(colours) < n) next
    colours <- unname(colours[seq_len(n)])
    names(colours) <- seq_len(n)
    pairs <- compare(list(aesthetic = "", colours = colours, helped = NULL), limit)
    if (all(pairs$eye == "grey")) return(unname(colours))
  }
  NULL
}

print.twinhues <- function(x, ...) {
  pairs <- x$pairs
  if (length(x$sets) == 0) {
    cat("No groups with their own colours in this plot\n")
    return(invisible(x))
  }
  open <- pairs[pairs$help == "", ]
  for (eye in names(eye_names)) {
    here <- open[open$eye == eye, ]
    # Said already: what everyone confuses, colour blind people confuse as well
    if (eye != "normal") {
      all <- open[open$eye == "normal", ]
      here <- here[!paste(here$aesthetic, here$a, here$b) %in% paste(all$aesthetic, all$a, all$b), ]
    }
    if (nrow(here) == 0) next
    cat("Hard to tell apart for ", eye_names[[eye]], "\n", sep = "")
    here <- here[order(here$distance), ]
    some <- utils_head(here, 8)
    cat(sprintf("  %s and %s%s\n", some$a, some$b, ifelse(some$distance < 4, "   (almost the same colour)", "")), sep = "")
    if (nrow(here) > 8) cat("  and", nrow(here) - 8, "more pairs\n")
    cat("\n")
  }
  if (nrow(open) == 0) cat("Everybody can tell these colours apart, also in black and white\n")
  else if (x$ok) cat("In colour, everybody can tell them apart\n")
  saved <- unique(pairs[pairs$help != "" & pairs$eye != "grey", c("a", "b", "help")])
  if (nrow(saved)) {
    some <- utils_head(saved, 4)
    cat(sprintf("%s and %s have similar colours, but the %s tells them apart\n", some$a, some$b, some$help), sep = "")
    if (nrow(saved) > 4) cat("and", nrow(saved) - 4, "more like that\n")
  }
  if (!x$ok) {
    for (set in x$sets) {
      if (!any(open$aesthetic == set$aesthetic & open$eye != "grey")) next
      colours <- better(length(set$colours), x$limit)
      if (is.null(colours)) {
        cat("No colours work for", length(set$colours), "groups. Write the names next to the lines, or use small plots\n")
      } else {
        cat("Try: + scale_", set$aesthetic, "_manual(values = c(", paste0('"', colours, '"', collapse = ", "), "))\n", sep = "")
      }
    }
  }
  invisible(x)
}

utils_head <- function(d, n) d[seq_len(min(n, nrow(d))), , drop = FALSE]
