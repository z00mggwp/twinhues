# Contributing

- `R/colours.R` turns colours into what others see, and measures how far apart they are
- `R/twinhues.R` reads the groups out of a plot, compares them and prints the result
- `R/see_as.R` draws the plot with other colours

`R CMD build . && R CMD check twinhues_*.tar.gz` runs the tests in `tests/test.R`.

A plot with a wrong answer is the best report. Please add code that makes the plot, with data that everybody has, like `mtcars` or `iris`.
