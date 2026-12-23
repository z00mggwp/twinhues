> **Note:** This project is no longer actively developed. The code and releases stay available.

# twinhues

About 1 in 12 men sees some of the colours in your plot as the same colour. twinhues tells you which groups they mix up, and gives you colours that work.

![One plot, seen by four kinds of eyes](docs/picture.png)

```r
library(twinhues)
twinhues(plot)
```

```text
Hard to tell apart for deuteranopia (red and green, the most common)
  Bursa and Izmir   (almost the same colour)
  Adana and Ankara

Hard to tell apart for protanopia (red and green)
  Bursa and Izmir   (almost the same colour)

Hard to tell apart for a black and white print
  Ankara and Izmir   (almost the same colour)
  Bursa and Izmir   (almost the same colour)
  Ankara and Bursa   (almost the same colour)

Try: + scale_colour_manual(values = c("#0072B2", "#E69F00", "#009E73", "#CC79A7"))
```

It looks at the finished ggplot2 plot, not only at the list of colours:

- Light colours and transparency count as they look on the background.
- If shape, line type, panel or the place on the axis tells two groups apart as well, that is fine, and it says so.
- The colours it suggests went through the same test first.

To see the plot with other eyes, as in the picture above:

```r
see_as(plot)
see_as(plot, eyes = c("normal", "tritan"))
```

Without an argument, both take the last plot you made. For other plots, give `twinhues()` the colours: `twinhues(c(good = "#4daf4a", bad = "#e41a1c"))`.

## Install

```r
install.packages(c("ggplot2", "farver"))
install.packages("https://github.com/z00mggwp/twinhues/releases/latest/download/twinhues.tar.gz", repos = NULL, type = "source")
```

R 4.1 or newer.

## In a test

```r
stopifnot(twinhues(plot)$ok)
```

`ok` is about colour vision. Black and white prints are listed, but they do not make it fail. The table with all pairs is in `twinhues(plot)$pairs`.

## How it works

Colours are changed to what somebody with full colour blindness sees, after Machado, Oliveira and Fernandes (2009). The result is the same as that of the package colorspace, which the tests check with 500 colours. Two colours are "hard to tell apart" if their distance (CIEDE2000) is under 10. That is a rule of thumb: thin lines and small points need more, large areas need less. You can change it with `limit`.

Colour scales for numbers are not checked, only groups.

## License

MIT
