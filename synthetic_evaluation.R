# ==============================================================================
# synthetic_evaluation.R
# Synthetic data evaluation: Set-1 to Set-8, four IVD methods, four properties.
#
# Run from the repository folder:  Rscript synthetic_evaluation.R
# Output (in results/):
#   Syn_1.png ... Syn_8.png   the FSs and their IVD results
#   IVD_values.csv            the IVD results
#   properties.csv            the evaluation of the four properties
# ==============================================================================

library(ggplot2)
library(gridExtra)
source("R/ivd.R")

OUT_DIR <- "results"
dir.create(OUT_DIR, showWarnings = FALSE)
METHODS <- c("IALC", "NUW", "DUW", "DU")

# ------------------------------------------------------------------------------
# Synthetic FSs
# ------------------------------------------------------------------------------
step  <- 0.001
x     <- seq(0, 10, by = step)
alpha <- seq(0, 1, by = step)
make_fs <- function(xp, yp) approx(xp, yp, xout = x)$y

fs_list <- list(
  make_fs(c(0,2,4,5,6,8,10),                 c(0,0,1,0.75,1,0,0)),
  make_fs(c(0,2,4,5,6,8,10),                 c(0,0,1,0.50,1,0,0)),
  make_fs(c(0,2,4,5,6,8,10),                 c(0,0,1,0.25,1,0,0)),
  make_fs(c(0,2,4,4.001,5.999,6,8,10),       c(0,0,1,0,0,1,0,0)),
  make_fs(c(0,2,4,4.5,5,5.5,6,8,10),         c(0,0,1,0.75,1,0.75,1,0,0)),
  make_fs(c(0,2,4,4.5,5,5.5,6,8,10),         c(0,0,1,0.50,1,0.50,1,0,0)),
  make_fs(c(0,2,4,4.5,5,5.5,6,8,10),         c(0,0,1,0.25,1,0.25,1,0,0)),
  make_fs(c(0,2,4,4.3,4.7,5,5.3,5.7,6,8,10), c(0,0,1,0,0,1,0,0,1,0,0))
)

# ------------------------------------------------------------------------------
# Four desirable properties
# iv: list of sub-intervals. Comparisons allow one grid step.
# ------------------------------------------------------------------------------

# Property 1: the IVD result lies within the support of the FS
support_subset <- function(y, iv) {
  all(sapply(iv, function(v) all(y[x > v[1] + step & x < v[2] - step] > 0)))
}

# Property 2: the IVD result contains the core of the FS
core_inclusion <- function(y, iv) {
  core <- x[y >= 1 - 1e-9]
  all(sapply(core, function(p) any(sapply(iv, function(v)
    p >= v[1] - step && p <= v[2] + step))))
}

# Property 3: number of peaks / number of sub-intervals
peak_ratio <- function(y, iv) (length(find_trough_points(x, y)) + 1) / length(iv)

# Property 4: total gap width / total trough area.
# Geometric area for IALC and DU; alpha-weighted area for NUW and DUW.
# All peaks are normal here, so the trough area lies between the outer core points.
trough_area <- function(y, method) {
  core   <- range(x[y >= 1 - 1e-9])
  inside <- x >= core[1] & x <= core[2]
  depth  <- if (method %in% c("NUW", "DUW")) 1 - y[inside]^2 else 1 - y[inside]
  sum(depth) * step
}
gaps <- function(iv) {
  if (length(iv) < 2) return(0)
  sapply(2:length(iv), function(i) iv[[i]][1] - iv[[i - 1]][2])
}

# Computed from the intervals rounded to two decimals, as reported in the paper.
# Rounding can change each gap by up to 0.01, so a total gap that matches the
# trough area within this rounding error gives a score of 1.
proportionality <- function(y, iv, method) {
  area <- trough_area(y, method)
  gap  <- gaps(lapply(iv, round, 2))
  if (abs(sum(gap) - area) <= 0.01 * length(gap) + 1e-6) return(1)
  round(sum(gap) / area, 2)
}

# ------------------------------------------------------------------------------
# Plot helpers
# ------------------------------------------------------------------------------
plot_fs <- function(x, y) {
  ggplot(data.frame(x = x, y = y), aes(x = x, y = y)) +
    geom_line(color = "#3498db", linewidth = 1) +
    scale_y_continuous(breaks = c(0, 0.5, 1)) +
    scale_x_continuous(limits = c(0, 10), breaks = seq(0, 10, 2), labels = NULL) +
    ylab(expression(mu(x))) + xlab(NULL) +
    theme_minimal() +
    theme(plot.margin  = unit(c(0.1, 0.2, 0.1, 0.4), "cm"),
          axis.title.y = element_text(size = 9))
}

plot_ivd_panel <- function(results) {
  p <- ggplot() +
    scale_y_continuous(breaks = seq_along(results), labels = names(results)) +
    scale_x_continuous(limits = c(0, 10), breaks = seq(0, 10, 2)) +
    xlab(NULL) + ylab(NULL) +
    theme_minimal() +
    theme(axis.text   = element_text(size = 10),
          axis.text.y = element_text(size = 9),
          plot.margin = unit(c(0.1, 0.2, 0.1, 0.45), "cm"))
  for (i in seq_along(results)) {
    for (iv in results[[i]]) {
      p <- p + geom_segment(
        data = data.frame(x = iv[1], xend = iv[2], y = i, yend = i),
        aes(x = x, xend = xend, y = y, yend = yend),
        color = "#e74c3c", linewidth = 1)
    }
  }
  p
}

# ------------------------------------------------------------------------------
# Run the evaluation
# ------------------------------------------------------------------------------
values <- properties <- NULL

for (k in seq_along(fs_list)) {
  y   <- fs_list[[k]]
  ivd <- lapply(setNames(METHODS, METHODS), function(m)
    IVD(x, y, alpha_levels = alpha, method = m))

  p <- arrangeGrob(plot_fs(x, y), plot_ivd_panel(ivd), ncol = 1, heights = c(2, 2.3))
  ggsave(file.path(OUT_DIR, paste0("Syn_", k, ".png")), p,
         width = 610, height = 360, units = "px", bg = "white")

  for (m in METHODS) {
    iv <- ivd[[m]]
    values <- rbind(values, data.frame(
      Set = k, Method = m,
      IVD = paste(sapply(iv, function(v) sprintf("[%.2f,%.2f]", v[1], v[2])), collapse = " ")))
    properties <- rbind(properties, data.frame(
      Set = k, Method = m,
      Support_subset          = support_subset(y, iv),
      Core_inclusion          = core_inclusion(y, iv),
      Peak_sub_interval_ratio = peak_ratio(y, iv),
      Proportionality         = proportionality(y, iv, m)))
  }
}

write.csv(values,     file.path(OUT_DIR, "IVD_values.csv"), row.names = FALSE)
write.csv(properties, file.path(OUT_DIR, "properties.csv"), row.names = FALSE)
print(values, row.names = FALSE)
print(properties, row.names = FALSE)
