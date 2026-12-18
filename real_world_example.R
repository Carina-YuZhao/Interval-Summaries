# ==============================================================================
# real_world_example.R
# Real-world example: rail passenger satisfaction with 14 service aspects.
# Fig. 13 of the paper and Fig. 10 of the supplementary material.
#
# Run from the repository folder:  Rscript real_world_example.R
# Output (in results/real_world/):
#   S1.png ... S14.png   the original and smoothed FSs, and the IVD results
#   IVD_values.csv       the IVD results
# ==============================================================================

library(ggplot2)
library(gridExtra)
source("R/ivd.R")

OUT_DIR <- file.path("results", "real_world")
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)
METHODS <- c("IALC", "NUW", "DUW", "DU")

# S1-S6: services at the station. S7-S14: services within the train coach (C).
ITEMS <- c(
  S1  = "Journey Information",    S2  = "Waiting Area",
  S3  = "Cleanliness",            S4  = "Staff Availability",
  S5  = "Staff Attitude",         S6  = "Toilet Cleanliness",
  S7  = "Seat Availability (C)",  S8  = "Cleanliness (C)",
  S9  = "WiFi Quality (C)",       S10 = "Seat Space (C)",
  S11 = "Staff Availability (C)", S12 = "Staff Attitude (C)",
  S13 = "Toilet Cleanliness (C)", S14 = "Info. Provision (C)"
)

# ------------------------------------------------------------------------------
# FSs: Interval Agreement Approach (IAA), then a running median smoother
# ------------------------------------------------------------------------------
data     <- read.csv(file.path("data", "rail_satisfaction_intervals.csv"))
x        <- seq(1, 5, by = 0.01)
alpha    <- seq(0, 1, by = 0.1)
SMOOTH_K <- 51

iaa <- function(intervals) {
  sapply(x, function(v) mean(intervals$Min <= v & intervals$Max >= v))
}
smooth_fs <- function(y) {
  as.numeric(runmed(y, k = SMOOTH_K, endrule = "constant", algorithm = "Turlach"))
}

# ------------------------------------------------------------------------------
# Color coding: maximum membership value of the original FS in a sub-interval
# ------------------------------------------------------------------------------
PALETTE <- c("#FDECEA", "#F9C9C2", "#F4A49A", "#EE7F72", "#E65C4F",
             "#D63B3B", "#BF2222", "#A01515", "#7D0A0A", "#5A0000")
Y_MAX   <- 0.45   # upper limit of the y-axis and of the color scale

peak_height <- function(y, v) max(y[x >= v[1] & x <= v[2]])
peak_color  <- function(h) PALETTE[findInterval(min(h / Y_MAX, 1), seq(0, 1, 0.1), rightmost.closed = TRUE)]

# ------------------------------------------------------------------------------
# Plot helpers
# ------------------------------------------------------------------------------
plot_fs <- function(y, y_smooth) {
  ggplot(data.frame(x = x, y = y, s = y_smooth), aes(x = x)) +
    geom_step(aes(y = y), color = "#3498db", linewidth = 1) +
    geom_step(aes(y = s), color = "grey65", linewidth = 0.35) +
    scale_y_continuous(limits = c(0, Y_MAX), breaks = c(0, 0.2, 0.4)) +
    scale_x_continuous(limits = c(1, 5), breaks = 1:5, labels = NULL, expand = c(0, 0)) +
    xlab(NULL) + ylab(NULL) +
    theme_minimal() +
    theme(axis.text.y = element_text(size = 9),
          plot.margin = unit(c(0.1, 0.2, 0.1, 0.4), "cm"))
}

plot_ivd_panel <- function(results, y) {
  p <- ggplot() +
    scale_y_continuous(breaks = seq_along(results), labels = names(results)) +
    scale_x_continuous(limits = c(1, 5), breaks = 1:5, expand = c(0, 0)) +
    xlab(NULL) + ylab(NULL) +
    theme_minimal() +
    theme(axis.text.x = element_text(size = 10),
          axis.text.y = element_text(size = 9),
          plot.margin = unit(c(0.1, 0.2, 0.1, 0.4), "cm"))
  for (i in seq_along(results)) {
    for (iv in results[[i]]) {
      p <- p + geom_segment(
        data = data.frame(x = iv[1], xend = iv[2], y = i, yend = i),
        aes(x = x, xend = xend, y = y, yend = yend),
        color = peak_color(peak_height(y, iv)), linewidth = 1)
    }
  }
  p
}

# Give both panels the same widths, so that their x-axes line up
stack_panels <- function(top, bottom) {
  top    <- ggplotGrob(top)
  bottom <- ggplotGrob(bottom)
  top$widths <- bottom$widths <- grid::unit.pmax(top$widths, bottom$widths)
  arrangeGrob(top, bottom, ncol = 1, heights = c(2, 2.3))
}

# ------------------------------------------------------------------------------
# Run the example
# ------------------------------------------------------------------------------
values <- NULL

for (s in names(ITEMS)) {
  y        <- iaa(data[data$Item == s, ])
  y_smooth <- smooth_fs(y)
  ivd <- lapply(setNames(METHODS, METHODS), function(m)
    IVD(x, y_smooth, alpha_levels = alpha, method = m))

  ggsave(file.path(OUT_DIR, paste0(s, ".png")),
         stack_panels(plot_fs(y, y_smooth), plot_ivd_panel(ivd, y)),
         width = 610, height = 360, units = "px", bg = "white")

  for (m in METHODS) {
    iv <- ivd[[m]]
    values <- rbind(values, data.frame(
      Item = s, Aspect = ITEMS[[s]], Method = m,
      IVD = paste(sapply(iv, function(v) sprintf("[%.2f,%.2f]", v[1], v[2])), collapse = " "),
      Peak_height = paste(sapply(iv, function(v) sprintf("%.2f", peak_height(y, v))), collapse = " ")))
  }
}

write.csv(values, file.path(OUT_DIR, "IVD_values.csv"), row.names = FALSE)
print(values, row.names = FALSE)
