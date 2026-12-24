# 08_regional_comparative_synthesis.R
# Title: Changing Climatic Seasonality and the Temporal Redistribution
#        of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 8 (Academic Edition): Regional comparative synthesis across 9 provinces
#         1. Summer onset comparison        5. Precip accumulation dates (P20/P50/P80)
#         2. Summer duration changes        6. Seasonal temperature trends
#         3. Winter duration changes        7. Seasonal precipitation trends
#         4. Spring & autumn transitions    8. Regional convergence/divergence (PCA & Cluster)
# Exports multi-sheet Excel + ALL 9 figures (PNG 300 DPI & vector PDF, auto-open)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(ggplot2)
  library(openxlsx)
})

# 1) Resolve Stage 6 & Stage 7 outputs (interactive fallback)
root_default <- file.path(
  path.expand("~"), "Desktop",
  "SE_Turkiye_Seasonality_1981_2025"
)
s6_xlsx <- file.path(
  root_default, "Stage6_Trend_Analysis_Outputs", "tables_xlsx",
  "Stage6_Trend_Analysis_1981_2025.xlsx"
)
s7_xlsx <- file.path(
  root_default, "Stage7_Period_Comparison_Academic", "tables_xlsx",
  "Stage7_Period_Comparison_Academic_1981_2025.xlsx"
)

if (file.exists(s6_xlsx) && file.exists(s7_xlsx)) {
  base_dir <- root_default
} else {
  message("Select Stage6_Trend_Analysis_1981_2025.xlsx...")
  s6_xlsx  <- file.choose()
  base_dir <- dirname(dirname(dirname(s6_xlsx)))
  cand_s7  <- file.path(base_dir, "Stage7_Period_Comparison_Academic", "tables_xlsx",
                        "Stage7_Period_Comparison_Academic_1981_2025.xlsx")
  s7_xlsx  <- if (file.exists(cand_s7)) cand_s7 else {
    message("Select Stage7_Period_Comparison_Academic_1981_2025.xlsx...")
    file.choose()
  }
}

city_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
                "Mardin", "Siirt", "Sanliurfa", "Sirnak")
period_order <- c("1981-1995", "1996-2010", "2011-2025")

trends_df <- openxlsx::read.xlsx(s6_xlsx, sheet = "All_Trends_Summary") %>%
  dplyr::mutate(province = factor(province, levels = city_order))
master_df <- openxlsx::read.xlsx(s6_xlsx, sheet = "Master_Annual_Input") %>%
  dplyr::mutate(province = factor(province, levels = city_order))
s7_desc   <- openxlsx::read.xlsx(s7_xlsx, sheet = "Period_Summary_Mean_SD") %>%
  dplyr::mutate(province = factor(province, levels = city_order),
                period   = factor(period, levels = period_order))
s7_tests  <- openxlsx::read.xlsx(s7_xlsx, sheet = "Tests_Effect_Sizes") %>%
  dplyr::mutate(province = factor(province, levels = city_order))

# Output folders
out_dir <- file.path(base_dir, "Stage8_Regional_Synthesis_Outputs")
fig_png <- file.path(out_dir, "figures_png_300dpi")
fig_pdf <- file.path(out_dir, "figures_pdf_vector")
tbl_dir <- file.path(out_dir, "tables_xlsx")
dir.create(fig_png, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_pdf, recursive = TRUE, showWarnings = FALSE)
dir.create(tbl_dir, recursive = TRUE, showWarnings = FALSE)

# 2) Regional convergence / divergence matrix (standardized Sen's slopes)
slope_wide <- trends_df %>%
  dplyr::select(province, variable, sen_per_year) %>%
  tidyr::pivot_wider(names_from = variable, values_from = sen_per_year)

prov_names <- as.character(slope_wide$province)
num_mat    <- as.matrix(slope_wide[, -1])
rownames(num_mat) <- prov_names
# Replace any all-NA or constant columns safely before scaling
col_ok  <- apply(num_mat, 2, function(z) sum(!is.na(z)) >= 3 && stats::sd(z, na.rm = TRUE) > 0)
num_mat <- num_mat[, col_ok, drop = FALSE]
for (j in seq_len(ncol(num_mat))) {
  num_mat[is.na(num_mat[, j]), j] <- mean(num_mat[, j], na.rm = TRUE)
}
scaled_mat <- scale(num_mat)

# PCA & Hierarchical Clustering (Ward.D2)
pca_fit <- stats::prcomp(scaled_mat, center = FALSE, scale. = FALSE)
var_exp <- round(100 * (pca_fit$sdev^2 / sum(pca_fit$sdev^2)), 1)
hc_fit  <- stats::hclust(stats::dist(scaled_mat, method = "euclidean"), method = "ward.D2")
cl_grp  <- stats::cutree(hc_fit, k = 3)

pca_df <- data.frame(
  province = factor(rownames(pca_fit$x), levels = city_order),
  PC1      = pca_fit$x[, 1],
  PC2      = pca_fit$x[, 2],
  cluster  = factor(paste0("Cluster ", cl_grp[rownames(pca_fit$x)]))
)

# Regional summary table (agreement count & mean slope across 9 provinces)
regional_consensus <- trends_df %>%
  dplyr::group_by(variable, label, group, unit_per_year) %>%
  dplyr::summarise(
    n_prov          = dplyr::n(),
    mean_sen_yr     = round(mean(sen_per_year, na.rm = TRUE), 4),
    sd_sen_yr       = round(sd(sen_per_year, na.rm = TRUE), 4),
    n_pos_trend     = sum(sen_per_year > 0, na.rm = TRUE),
    n_neg_trend     = sum(sen_per_year < 0, na.rm = TRUE),
    n_sig_mmk_p05   = sum(!is.na(mmk_p) & mmk_p < 0.05),
    n_sig_pett_p10  = sum(!is.na(pettitt_p) & pettitt_p < 0.10),
    dominant_signal = ifelse(n_pos_trend >= 7, "Consistent Increase",
                             ifelse(n_neg_trend >= 7, "Consistent Decrease", "Spatially Mixed")),
    .groups = "drop"
  )

# 3) Export Excel workbook
xlsx_out <- file.path(tbl_dir, "Stage8_Regional_Synthesis_1981_2025.xlsx")
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "Regional_Consensus")
openxlsx::writeData(wb, "Regional_Consensus", regional_consensus)
openxlsx::addWorksheet(wb, "Province_Sen_Slope_Matrix")
openxlsx::writeData(wb, "Province_Sen_Slope_Matrix", slope_wide)
openxlsx::addWorksheet(wb, "PCA_Clusters")
openxlsx::writeData(wb, "PCA_Clusters", pca_df)
openxlsx::saveWorkbook(wb, xlsx_out, overwrite = TRUE)

# 4) Journal-grade theme & helpers
theme_journal <- ggplot2::theme_bw(base_size = 10.5) +
  ggplot2::theme(
    panel.grid.major = ggplot2::element_line(color = "#E6E8EB", linewidth = 0.35),
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#ECEFF4", color = "#2E3440", linewidth = 0.6),
    strip.text = ggplot2::element_text(face = "bold", size = 9.5, color = "#2E3440"),
    plot.title = ggplot2::element_text(face = "bold", size = 12.5, color = "#111827"),
    plot.subtitle = ggplot2::element_text(size = 9.2, color = "#374151"),
    axis.text = ggplot2::element_text(color = "#1F2937"),
    legend.position = "bottom"
  )

fig_paths <- character(0)
save_both <- function(plot_obj, stem, w = 11.8, h = 6.8) {
  p_png <- file.path(fig_png, paste0(stem, ".png"))
  p_pdf <- file.path(fig_pdf, paste0(stem, ".pdf"))
  ggplot2::ggsave(p_png, plot_obj, width = w, height = h, dpi = 300)
  try(ggplot2::ggsave(p_pdf, plot_obj, width = w, height = h, device = cairo_pdf), silent = TRUE)
  fig_paths <<- c(fig_paths, p_png)
}

# Fig 8.1: Summer onset dates across 9 provinces (mean +/- SD by period)
f1_df <- s7_desc %>% dplyr::filter(variable == "summer_onset")
save_both(
  ggplot2::ggplot(f1_df, ggplot2::aes(x = province, y = mean, color = period, group = period)) +
    ggplot2::geom_point(position = ggplot2::position_dodge(width = 0.45), size = 2.8) +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = mean - sd, ymax = mean + sd),
                           position = ggplot2::position_dodge(width = 0.45), width = 0.2, linewidth = 0.6) +
    ggplot2::scale_color_manual(values = c("1981-1995" = "#0072B2", "1996-2010" = "#E69F00", "2011-2025" = "#D55E00")) +
    ggplot2::labs(title = "Comparative Summer Onset Dates Across Nine Provinces",
                  subtitle = "Sub-period mean DOY (+/- 1 SD) | 1981-1995 vs. 1996-2010 vs. 2011-2025",
                  x = "Province", y = "Summer Onset (DOY)", color = "Sub-Period") +
    theme_journal + ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 25, hjust = 1)),
  "Fig8_01_Summer_Onset_Comparison_EN"
)

# Fig 8.2: Summer duration changes (Sen's slope days/decade + Period shift)
f2_df <- trends_df %>% dplyr::filter(variable == "summer_dur")
save_both(
  ggplot2::ggplot(f2_df, ggplot2::aes(x = reorder(province, sen_per_decade), y = sen_per_decade, fill = mmk_p < 0.05)) +
    ggplot2::geom_col(width = 0.68, color = "#1F2937", linewidth = 0.35) +
    ggplot2::geom_hline(yintercept = 0, color = "#111111", linewidth = 0.5) +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%+.1f", sen_per_decade)),
                       vjust = ifelse(f2_df$sen_per_decade >= 0, -0.45, 1.35), size = 3.2) +
    ggplot2::scale_fill_manual(values = c("TRUE" = "#D55E00", "FALSE" = "#94A3B8"),
                               labels = c("TRUE" = "MMK p < 0.05", "FALSE" = "Not significant")) +
    ggplot2::labs(title = "Regional Comparison of Summer Duration Trends (1981-2025)",
                  subtitle = "Sen's slope in days per decade across Southeastern Turkiye",
                  x = "Province", y = "Change in Summer Duration (days/decade)", fill = "Significance") +
    theme_journal + ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 25, hjust = 1)),
  "Fig8_02_Summer_Duration_Trends_EN"
)

# Fig 8.3: Winter duration changes (Sen's slope days/decade)
f3_df <- trends_df %>% dplyr::filter(variable == "winter_dur")
save_both(
  ggplot2::ggplot(f3_df, ggplot2::aes(x = reorder(province, sen_per_decade), y = sen_per_decade, fill = mmk_p < 0.05)) +
    ggplot2::geom_col(width = 0.68, color = "#1F2937", linewidth = 0.35) +
    ggplot2::geom_hline(yintercept = 0, color = "#111111", linewidth = 0.5) +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%+.1f", sen_per_decade)),
                       vjust = ifelse(f3_df$sen_per_decade >= 0, -0.45, 1.35), size = 3.2) +
    ggplot2::scale_fill_manual(values = c("TRUE" = "#0072B2", "FALSE" = "#94A3B8"),
                               labels = c("TRUE" = "MMK p < 0.05", "FALSE" = "Not significant")) +
    ggplot2::labs(title = "Regional Comparison of Winter Duration Trends (1981-2025)",
                  subtitle = "Sen's slope in days per decade (cold days < 10 deg C)",
                  x = "Province", y = "Change in Winter Duration (days/decade)", fill = "Significance") +
    theme_journal + ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 25, hjust = 1)),
  "Fig8_03_Winter_Duration_Trends_EN"
)

# Fig 8.4: Spring & Autumn transition trend comparison
f4_df <- trends_df %>%
  dplyr::filter(variable %in% c("spring_onset", "autumn_onset")) %>%
  dplyr::mutate(transition = ifelse(variable == "spring_onset", "Spring Onset", "Autumn Onset"))
save_both(
  ggplot2::ggplot(f4_df, ggplot2::aes(x = province, y = sen_per_decade, fill = transition)) +
    ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.72), width = 0.65, color = "#1F2937", linewidth = 0.3) +
    ggplot2::geom_hline(yintercept = 0, color = "#111111", linewidth = 0.5) +
    ggplot2::scale_fill_manual(values = c("Spring Onset" = "#009E73", "Autumn Onset" = "#CC79A7")) +
    ggplot2::labs(title = "Spring and Autumn Transition Shifts Across Nine Provinces",
                  subtitle = "Negative = earlier arrival; Positive = later arrival (days/decade, 1981-2025)",
                  x = "Province", y = "Sen's Slope (days/decade)", fill = "Transition") +
    theme_journal + ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 25, hjust = 1)),
  "Fig8_04_Spring_Autumn_Transitions_EN"
)

# Fig 8.5: Cumulative precipitation dates (P20, P50, P80) trend comparison
f5_df <- trends_df %>% dplyr::filter(variable %in% c("p20_doy", "p50_doy", "p80_doy"))
save_both(
  ggplot2::ggplot(f5_df, ggplot2::aes(x = province, y = sen_per_decade, fill = label)) +
    ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.76), width = 0.68, color = "#1F2937", linewidth = 0.3) +
    ggplot2::geom_hline(yintercept = 0, color = "#111111", linewidth = 0.5) +
    ggplot2::scale_fill_manual(values = c("#56B4E9", "#0072B2", "#003F5C")) +
    ggplot2::labs(title = "Shifts in Cumulative Precipitation Timing (P20, P50, P80)",
                  subtitle = "Sen's slope in days per decade across nine provinces (1981-2025)",
                  x = "Province", y = "Sen's Slope (days/decade)", fill = "Metric") +
    theme_journal + ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 25, hjust = 1)),
  "Fig8_05_Precip_Accumulation_Dates_EN"
)

# Fig 8.6: Seasonal temperature trends heatmap (deg C / year)
f6_df <- trends_df %>% dplyr::filter(group == "Seasonal_Temp")
save_both(
  ggplot2::ggplot(f6_df, ggplot2::aes(x = label, y = province, fill = sen_per_year)) +
    ggplot2::geom_tile(color = "#FFFFFF", linewidth = 0.7) +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%+.3f%s", sen_per_year, ifelse(mmk_p < 0.05, "*", ""))), size = 3.2) +
    ggplot2::scale_fill_gradient2(low = "#0072B2", mid = "#F8FAFC", high = "#D55E00", midpoint = 0) +
    ggplot2::labs(title = "Seasonal Mean Temperature Trends Across Nine Provinces",
                  subtitle = "Sen's slope in deg C/year (* indicates Modified Mann-Kendall p < 0.05)",
                  x = "Season", y = "Province", fill = "deg C/yr") +
    theme_journal,
  "Fig8_06_Seasonal_Temp_Heatmap_EN", w = 10.5, h = 6.8
)

# Fig 8.7: Seasonal precipitation trends heatmap (mm / year)
f7_df <- trends_df %>% dplyr::filter(group == "Seasonal_Precip")
save_both(
  ggplot2::ggplot(f7_df, ggplot2::aes(x = label, y = province, fill = sen_per_year)) +
    ggplot2::geom_tile(color = "#FFFFFF", linewidth = 0.7) +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%+.2f%s", sen_per_year, ifelse(mmk_p < 0.05, "*", ""))), size = 3.2) +
    ggplot2::scale_fill_gradient2(low = "#B7791F", mid = "#F8FAFC", high = "#0072B2", midpoint = 0) +
    ggplot2::labs(title = "Seasonal Total Precipitation Trends Across Nine Provinces",
                  subtitle = "Sen's slope in mm/year (* indicates Modified Mann-Kendall p < 0.05)",
                  x = "Season", y = "Province", fill = "mm/yr") +
    theme_journal,
  "Fig8_07_Seasonal_Precip_Heatmap_EN", w = 10.5, h = 6.8
)

# Fig 8.8: Regional convergence / divergence (PCA biplot with Ward.D2 clusters)
save_both(
  ggplot2::ggplot(pca_df, ggplot2::aes(x = PC1, y = PC2, color = cluster, label = province)) +
    ggplot2::geom_hline(yintercept = 0, linetype = "dashed", color = "#94A3B8") +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed", color = "#94A3B8") +
    ggplot2::geom_point(size = 4.2) +
    ggplot2::geom_text(vjust = -1.0, size = 3.4, fontface = "bold", show.legend = FALSE) +
    ggplot2::scale_color_manual(values = c("#0072B2", "#D55E00", "#009E73")) +
    ggplot2::labs(
      title = "Regional Typology of Climatic Seasonality Shifts (PCA & Ward.D2)",
      subtitle = sprintf("Standardized Sen's slopes across 17 indicators | PC1: %.1f%%, PC2: %.1f%% variance",
                         var_exp[1], var_exp[2]),
      x = sprintf("PC1 (%.1f%%)", var_exp[1]),
      y = sprintf("PC2 (%.1f%%)", var_exp[2]),
      color = "Regime Cluster"
    ) +
    theme_journal,
  "Fig8_08_Regional_PCA_Clusters_EN", w = 10.5, h = 7.0
)

# Fig 8.9: Regional signal agreement summary (# provinces positive vs negative)
agr_df <- regional_consensus %>%
  dplyr::select(label, n_pos_trend, n_neg_trend) %>%
  tidyr::pivot_longer(-label, names_to = "direction", values_to = "count") %>%
  dplyr::mutate(direction = ifelse(direction == "n_pos_trend", "Positive Slope", "Negative Slope"))

save_both(
  ggplot2::ggplot(agr_df, ggplot2::aes(x = reorder(label, count), y = count, fill = direction)) +
    ggplot2::geom_col(position = "stack", width = 0.72, color = "#FFFFFF") +
    ggplot2::coord_flip() +
    ggplot2::scale_fill_manual(values = c("Positive Slope" = "#D55E00", "Negative Slope" = "#0072B2")) +
    ggplot2::labs(
      title = "Regional Signal Agreement Across Nine Provinces (1981-2025)",
      subtitle = "Number of provinces exhibiting positive vs. negative Sen's slopes per indicator",
      x = "Climatic Indicator", y = "Number of Provinces (out of 9)", fill = "Trend Direction"
    ) +
    theme_journal,
  "Fig8_09_Regional_Consensus_Agreement_EN", w = 11.2, h = 7.4
)

# 5) Auto-open folder, Excel workbook, and ALL 9 PNG figures
if (.Platform$OS.type == "windows") {
  shell.exec(out_dir)
  shell.exec(xlsx_out)
  for (fp in fig_paths) {
    shell.exec(fp)
    Sys.sleep(0.2)
  }
} else if (Sys.info()["sysname"] == "Darwin") {
  system2("open", out_dir)
}

message("Stage 8 complete. Total figures exported: ", length(fig_paths), " in ", out_dir)