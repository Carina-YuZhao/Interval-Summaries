# ==============================================================================
# extended_synthetic_evaluation.R
# Extended synthetic data evaluation: Set-9 to Set-17, four IVD methods.
# Figs. 10-12 of the paper and Figs. 7-9 of the supplementary material.
#
# Run from the repository folder:  Rscript extended_synthetic_evaluation.R
# Output (in results/extended_synthetic/):
#   Syn_9.png ... Syn_17.png   the FSs and their IVD results
#   IVD_values.csv             the IVD results
# ==============================================================================

library(ggplot2)
library(gridExtra)
source("R/ivd.R")

OUT_DIR <- file.path("results", "extended_synthetic")
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)
METHODS <- c("IALC", "NUW", "DUW", "DU")

# ------------------------------------------------------------------------------
# Synthetic FSs
# ------------------------------------------------------------------------------
step  <- 0.001
x     <- seq(0, 10, by = step)
alpha <- seq(0, 1, by = step)
make_fs <- function(xp, yp) approx(xp, yp, xout = x)$y

# Uniform random noise, added within the support of the FS only
NOISE_SEED <- 41
NOISE_EPS  <- 0.08
NOISE_STEP <- 0.1
add_noise <- function(y) {
  set.seed(NOISE_SEED)
  xn     <- seq(0, 10, by = NOISE_STEP)
  noise  <- approx(xn, runif(length(xn), -NOISE_EPS, NOISE_EPS), xout = x)$y
  inside <- y > 0
  y[inside] <- y[inside] + noise[inside]
  pmin(pmax(y, 0), 1)
}

# Set-9 to Set-11: asymmetric peaks, trough at 0, 0.2, and 0.4
asymmetric <- list(
  make_fs(c(0,2,3,4,6,7,8,10), c(0,0,1,0,0,0.5,0,0)),
  make_fs(c(0,2,3,5,7,8,10),   c(0,0,1,0.2,0.5,0,0)),
  make_fs(c(0,2,3,5,7,8,10),   c(0,0,1,0.4,0.5,0,0))
)

# Set-15 to Set-17: plateau at 0.5 - flat, with a dip, and with a spike
plateau <- list(
  make_fs(c(0,2,3,3.5,6.5,7,8,10),             c(0,0,1,0.5,0.5,1,0,0)),
  make_fs(c(0,2,3,3.5,3.9,4,4.1,6.5,7,8,10),   c(0,0,1,0.5,0.5,0.4,0.5,0.5,1,0,0)),
  make_fs(c(0,2,3,3.5,3.9,4,4.1,6.5,7,8,10),   c(0,0,1,0.5,0.5,0.6,0.5,0.5,1,0,0))
)

# Set-12 to Set-14: Set-9 to Set-11 with noise
fs_list <- c(asymmetric, lapply(asymmetric, add_noise), plateau)
names(fs_list) <- 9:17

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
values <- NULL

for (k in names(fs_list)) {
  y   <- fs_list[[k]]
  ivd <- lapply(setNames(METHODS, METHODS), function(m)
    IVD(x, y, alpha_levels = alpha, method = m))

  p <- arrangeGrob(plot_fs(x, y), plot_ivd_panel(ivd), ncol = 1, heights = c(2, 2.3))
  ggsave(file.path(OUT_DIR, paste0("Syn_", k, ".png")), p,
         width = 610, height = 360, units = "px", bg = "white")

  for (m in METHODS) {
    values <- rbind(values, data.frame(
      Set = k, Method = m,
      IVD = paste(sapply(ivd[[m]], function(v) sprintf("[%.2f,%.2f]", v[1], v[2])), collapse = " ")))
  }
}

write.csv(values, file.path(OUT_DIR, "IVD_values.csv"), row.names = FALSE)
print(values, row.names = FALSE)
