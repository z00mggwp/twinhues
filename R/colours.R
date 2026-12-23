# Machado, Oliveira and Fernandes 2009, full colour blindness. They work on linear light.
eyes <- list(
  protan = rbind(c(0.152286, 1.052583, -0.204868), c(0.114503, 0.786281, 0.099216), c(-0.003882, -0.048116, 1.051998)),
  deutan = rbind(c(0.367322, 0.860646, -0.227968), c(0.280085, 0.672501, 0.047413), c(-0.011820, 0.042940, 0.968881)),
  tritan = rbind(c(1.255528, -0.076749, -0.178779), c(-0.078411, 0.930809, 0.147602), c(0.004733, 0.691367, 0.303900)),
  grey = rbind(c(0.2126, 0.7152, 0.0722), c(0.2126, 0.7152, 0.0722), c(0.2126, 0.7152, 0.0722))
)

eye_names <- c(
  normal = "everyone",
  deutan = "deuteranopia (red and green, the most common)",
  protan = "protanopia (red and green)",
  tritan = "tritanopia (blue and yellow, rare)",
  grey = "a black and white print"
)

to_linear <- function(v) ifelse(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055)^2.4)
from_linear <- function(v) ifelse(v <= 0.0031308, v * 12.92, 1.055 * v^(1 / 2.4) - 0.055)

#' How somebody sees colours. NA stays NA, and transparency is kept
#' @noRd
seen_by <- function(colours, eye) {
  known <- !is.na(colours)
  if (eye == "normal" || !any(known)) return(colours)
  rgba <- grDevices::col2rgb(colours[known], alpha = TRUE) / 255
  seen <- eyes[[eye]] %*% to_linear(rgba[1:3, , drop = FALSE])
  seen <- from_linear(pmin(pmax(seen, 0), 1))
  dim(seen) <- c(3, sum(known))
  colours[known] <- grDevices::rgb(seen[1, ], seen[2, ], seen[3, ], rgba[4, ])
  colours
}

#' Colours with transparency, as they look on their background
#' @noRd
on_background <- function(colours, alpha, background) {
  top <- grDevices::col2rgb(colours, alpha = TRUE) / 255
  below <- as.vector(grDevices::col2rgb(background)) / 255
  strength <- top[4, ] * alpha
  mixed <- sweep(top[1:3, , drop = FALSE], 2, strength, "*") + outer(below, 1 - strength)
  grDevices::rgb(mixed[1, ], mixed[2, ], mixed[3, ])
}

#' CIEDE2000, all against all
#' @noRd
distances <- function(colours) {
  farver::compare_colour(t(grDevices::col2rgb(colours)), from_space = "rgb", method = "cie2000")
}
