library(ggplot2)
library(twinhues)
inside <- asNamespace("twinhues")
check <- function(name, right) {
  cat(if (isTRUE(right)) "ok     " else "FAILED ", name, "\n", sep = "")
  if (!isTRUE(right)) failed <<- failed + 1
}
failed <- 0
has <- function(result, a, b, eye) any(result$pairs$a == a & result$pairs$b == b & result$pairs$eye == eye & result$pairs$help == "")

# Red and green, the classic
signals <- c(good = "#5AA02C", bad = "#C04A1E")
r <- twinhues(signals)
print(r)
check("red and green are a problem for deuteranopia", has(r, "good", "bad", "deutan") || has(r, "good", "bad", "protan"))
check("but not for everyone", !has(r, "good", "bad", "normal"))
check("so it is not ok", !r$ok)

r <- twinhues(c(a = "#0072B2", b = "#E69F00"))
check("blue and orange are fine", r$ok)

p <- ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Species)) + geom_point()
r <- twinhues(p + scale_colour_manual(values = c("#5AA02C", "#C04A1E", "#0072B2")))
print(r)
check("finds the groups of a plot", has(r, "setosa", "versicolor", "deutan") || has(r, "setosa", "versicolor", "protan"))
r <- twinhues(p + aes(shape = Species) + scale_colour_manual(values = c("#5AA02C", "#C04A1E", "#0072B2")))
print(r)
check("shapes help", r$ok && any(r$pairs$help == "shape"))
r <- twinhues(p + facet_wrap(~Species) + scale_colour_manual(values = c("#5AA02C", "#C04A1E", "#0072B2")))
check("panels help", r$ok)

bars <- data.frame(year = rep(c("2025", "2026"), each = 2), kind = c("a", "b"), n = 1:4)
red_green <- scale_fill_manual(values = c("#5AA02C", "#C04A1E"))
check("bars at their own place are fine", twinhues(ggplot(bars, aes(kind, n, fill = kind)) + geom_col() + red_green)$ok)
check("bars next to each other are not", !twinhues(ggplot(bars, aes(year, n, fill = kind)) + geom_col(position = "dodge") + red_green)$ok)

many <- data.frame(x = 1:12, y = 1:12, g = letters[1:12])
r <- twinhues(ggplot(many, aes(x, y, colour = g)) + geom_point())
print(r)
check("twelve default colours do not work", !r$ok)
strong <- twinhues(p + scale_colour_manual(values = c("#0072B2", "#56B4E9", "#E69F00")))
weak <- twinhues(p + geom_point(alpha = 0.1) + scale_colour_manual(values = c("#0072B2", "#56B4E9", "#E69F00")))
check("the strongest layer counts", identical(strong$sets[[1]]$colours, weak$sets[[1]]$colours))
weak <- twinhues(ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Species)) + geom_point(alpha = 0.08))
check("transparency makes colours alike", nrow(weak$pairs) > nrow(twinhues(p)$pairs))
check("numbers as colours are left alone", length(twinhues(ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Petal.Width)) + geom_point())$sets) == 0)
check("a plot without colours", twinhues(ggplot(iris, aes(Sepal.Length, Sepal.Width)) + geom_point())$ok)

# Its own advice has to pass its own test
for (n in 2:8) {
  colours <- inside$better(n, 10)
  check(paste("there are colours for", n), !is.null(colours) && twinhues(stats::setNames(colours, seq_len(n)))$ok)
}

# Against another implementation
if (requireNamespace("colorspace", quietly = TRUE)) {
  set.seed(1)
  colours <- grDevices::rgb(runif(500), runif(500), runif(500))
  for (eye in c("deutan", "protan", "tritan")) {
    other <- get(eye, asNamespace("colorspace"))(colours, linear = TRUE)
    off <- max(abs(col2rgb(other) - col2rgb(inside$seen_by(colours, eye))))
    check(paste(eye, "is the same as in colorspace, off by at most", off), off <= 1)
  }
}

pdf(NULL)
view <- see_as(p + geom_smooth(method = "lm", formula = y ~ x))
print(view)
used <- character()
collect <- function(g) {
  used <<- c(used, unlist(g$gp[c("col", "fill")]))
  for (child in c(as.list(g$children), if (inherits(g, "gtable")) g$grobs)) collect(child)
}
collect(view$grobs$grey)
used <- used[!is.na(used)]
rgb <- col2rgb(used)
check("black and white has no colours left", all(apply(rgb, 2, function(v) diff(range(v))) <= 1))
if (failed > 0) stop(failed, " failed")
cat("DONE\n")
