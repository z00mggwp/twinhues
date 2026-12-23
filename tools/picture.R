# The picture in the README
library(ggplot2)
library(twinhues)
set.seed(4)
months <- seq(as.Date("2025-01-01"), by = "month", length.out = 18)
sales <- do.call(rbind, Map(function(shop, start, slope) {
  data.frame(month = months, shop = shop, sales = start + slope * seq_along(months) + cumsum(rnorm(18, 0, 2)))
}, c("Ankara", "Izmir", "Bursa", "Adana"), c(40, 46, 30, 58), c(1.4, 0.7, 2.2, -0.6)))
p <- ggplot(sales, aes(month, sales, colour = shop)) +
  geom_line(linewidth = 1.1) + geom_point(size = 2) +
  scale_colour_manual(values = c(Adana = "#5AA02C", Ankara = "#C04A1E", Bursa = "#3A6EA5", Izmir = "#7F5FA8")) +
  labs(x = NULL, y = NULL, colour = NULL) + theme_minimal(base_size = 12)
print(twinhues(p))
png("picture.png", 1800, 1200, res = 180)
print(see_as(p))
dev.off()
