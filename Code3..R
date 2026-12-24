# 03_climatological_baseline.R
# Project: Changing Climatic Seasonality and the Temporal Redistribution
#          of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 3: General climatological baseline, anomalies, seasonal shares,
#          publication-grade English figures, Excel export, auto-open folder/files

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(ggplot2)
  library(openxlsx)
})

# 1) Locate Stage 2 outputs (interactive fallback)
root_default <- file.path(
  path.expand("~"), "Desktop",
  "SE_Turkiye_Seasonality_1981_2025"
)
ann_path <- file.path(root_default, "data_clean", "annual_1981_2025.rds")
mon_path <- file.path(root_default, "data_clean", "monthly_1981_2025.rds")
sea_path <- file.path(root_default, "data_clean", "seasonal_1981_2025.rds")

if (file.exists(ann_path) && file.exists(mon_path) && file.exists(sea_path)) {
  annual_df   <- readRDS(ann_path)
  monthly_df  <- readRDS(mon_path)
  seasonal_df <- readRDS(sea_path)
  base_dir    <- root_default
} else {
  message("Stage 2 RDS files not found. Select annual_1981_2025.rds...")
  picked_ann <- file.choose()
  base_dir   <- dirname(dirname(picked_ann))
  annual_df  <- readRDS(picked_ann)
  monthly_df <- readRDS(file.path(base_dir, "data_clean", "monthly_1981_2025.rds"))
  seasonal_df <- readRDS(file.path(base_dir, "data_clean", "seasonal_1981_2025.rds"))
}

# Create dedicated Stage 3 folder (new directory for Excel & English figures)
stage3_dir  <- file.path(base_dir, "Stage3_Climatology_Outputs")
fig_dir     <- file.path(stage3_dir, "figures_en")
tbl_dir     <- file.path(stage3_dir, "tables_xlsx")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tbl_dir, recursive = TRUE, showWarnings = FALSE)

# Ensure clean factor order
city_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
                "Mardin", "Siirt", "Sanliurfa", "Sirnak")
season_order <- c("DJF", "MAM", "JJA", "SON")

annual_df <- annual_df %>%
  dplyr::mutate(province = factor(province, levels = city_order))

monthly_df <- monthly_df %>%
  dplyr::mutate(
    province = factor(province, levels = city_order),
    month_lbl = factor(month.abb[month], levels = month.abb)
  )

seasonal_df <- seasonal_df %>%
  dplyr::mutate(
    province = factor(province, levels = city_order),
    season   = factor(season, levels = season_order)
  )

# 2) Annual descriptive statistics (Mean, Min, Max, SD, CV%)
annual_stats <- annual_df %>%
  dplyr::group_by(province) %>%
  dplyr::summarise(
    n_years          = sum(!is.na(T2M_annual_C)),
    T2M_mean_C       = round(mean(T2M_annual_C, na.rm = TRUE), 2),
    T2M_min_C        = round(min(T2M_annual_C, na.rm = TRUE), 2),
    T2M_max_C        = round(max(T2M_annual_C, na.rm = TRUE), 2),
    T2M_sd_C         = round(sd(T2M_annual_C, na.rm = TRUE), 2),
    T2M_cv_pct       = round(100 * sd(T2M_annual_C, na.rm = TRUE) / abs(mean(T2M_annual_C, na.rm = TRUE)), 2),
    PREC_mean_mm     = round(mean(PREC_annual_mm, na.rm = TRUE), 1),
    PREC_min_mm      = round(min(PREC_annual_mm, na.rm = TRUE), 1),
    PREC_max_mm      = round(max(PREC_annual_mm, na.rm = TRUE), 1),
    PREC_sd_mm       = round(sd(PREC_annual_mm, na.rm = TRUE), 1),
    PREC_cv_pct      = round(100 * sd(PREC_annual_mm, na.rm = TRUE) / mean(PREC_annual_mm, na.rm = TRUE), 2),
    .groups = "drop"
  )

# 3) Monthly climatology (1981-2025)
monthly_clim <- monthly_df %>%
  dplyr::group_by(province, month, month_lbl) %>%
  dplyr::summarise(
    T2M_mean_C  = round(mean(T2M_mean, na.rm = TRUE), 2),
    T2M_sd_C    = round(sd(T2M_mean, na.rm = TRUE), 2),
    PREC_mean_mm = round(mean(PREC_total_mm, na.rm = TRUE), 1),
    PREC_cv_pct = round(100 * sd(PREC_total_mm, na.rm = TRUE) / mean(PREC_total_mm, na.rm = TRUE), 1),
    .groups = "drop"
  )

# 4) Seasonal climatology & precipitation contribution shares (%)
seasonal_clim <- seasonal_df %>%
  dplyr::group_by(province, season) %>%
  dplyr::summarise(
    T2M_mean_C   = round(mean(T2M_season_C, na.rm = TRUE), 2),
    T2M_min_C    = round(min(T2M_season_C, na.rm = TRUE), 2),
    T2M_max_C    = round(max(T2M_season_C, na.rm = TRUE), 2),
    T2M_sd_C     = round(sd(T2M_season_C, na.rm = TRUE), 2),
    T2M_cv_pct   = round(100 * sd(T2M_season_C, na.rm = TRUE) / abs(mean(T2M_season_C, na.rm = TRUE)), 2),
    PREC_mean_mm = round(mean(PREC_season_mm, na.rm = TRUE), 1),
    PREC_min_mm  = round(min(PREC_season_mm, na.rm = TRUE), 1),
    PREC_max_mm  = round(max(PREC_season_mm, na.rm = TRUE), 1),
    PREC_sd_mm   = round(sd(PREC_season_mm, na.rm = TRUE), 1),
    PREC_cv_pct  = round(100 * sd(PREC_season_mm, na.rm = TRUE) / mean(PREC_season_mm, na.rm = TRUE), 2),
    .groups = "drop"
  ) %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(
    PREC_share_pct = round(100 * PREC_mean_mm / sum(PREC_mean_mm, na.rm = TRUE), 2)
  ) %>%
  dplyr::ungroup()

# 5) Annual temperature & precipitation anomalies (relative to 1981-2025 baseline)
annual_anom <- annual_df %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(
    T2M_base_C    = mean(T2M_annual_C, na.rm = TRUE),
    PREC_base_mm  = mean(PREC_annual_mm, na.rm = TRUE),
    T2M_anom_C    = round(T2M_annual_C - T2M_base_C, 2),
    PREC_anom_mm  = round(PREC_annual_mm - PREC_base_mm, 1),
    PREC_anom_pct = round(100 * (PREC_annual_mm - PREC_base_mm) / PREC_base_mm, 2)
  ) %>%
  dplyr::ungroup()

# 6) Export Excel workbook in new Stage 3 folder
xlsx_out <- file.path(tbl_dir, "Stage3_Climatological_Baseline_1981_2025.xlsx")
wb <- openxlsx::createWorkbook()
add_sheet <- function(name, df) {
  openxlsx::addWorksheet(wb, name)
  openxlsx::writeData(wb, name, df)
}
add_sheet("Annual_Stats", annual_stats)
add_sheet("Monthly_Climatology", monthly_clim)
add_sheet("Seasonal_Climatology_Shares", seasonal_clim)
add_sheet("Annual_Anomalies", annual_anom)
openxlsx::saveWorkbook(wb, xlsx_out, overwrite = TRUE)

# 7) Publication-grade English figures (ASCII-safe labels)
theme_pub <- ggplot2::theme_bw(base_size = 11) +
  ggplot2::theme(
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#F2F4F7", color = "#333333"),
    strip.text = ggplot2::element_text(face = "bold", size = 10),
    plot.title = ggplot2::element_text(face = "bold", size = 13),
    plot.subtitle = ggplot2::element_text(size = 10, color = "#444444"),
    legend.position = "bottom"
  )

# Fig 3.1: Monthly temperature & precipitation climatology
p_clim <- ggplot2::ggplot(monthly_clim, ggplot2::aes(x = month_lbl)) +
  ggplot2::geom_col(ggplot2::aes(y = PREC_mean_mm), fill = "#4C78A8", alpha = 0.75, width = 0.7) +
  ggplot2::geom_line(ggplot2::aes(y = T2M_mean_C * 5, group = 1), color = "#D62728", linewidth = 0.9) +
  ggplot2::geom_point(ggplot2::aes(y = T2M_mean_C * 5), color = "#D62728", size = 1.4) +
  ggplot2::scale_y_continuous(
    name = "Mean Monthly Precipitation (mm)",
    sec.axis = ggplot2::sec_axis(~ . / 5, name = "Mean Temperature (deg C)")
  ) +
  ggplot2::facet_wrap(~ province, ncol = 3, scales = "free_y") +
  ggplot2::labs(
    title = "Monthly Temperature and Precipitation Climatology (1981-2025)",
    subtitle = "Southeastern Turkiye (NASA POWER) | Bars: precipitation (mm), Line: T2M (deg C)",
    x = "Month"
  ) +
  theme_pub

fig1_path <- file.path(fig_dir, "Fig3_1_Monthly_Climatology_EN.png")
ggplot2::ggsave(fig1_path, p_clim, width = 13, height = 8.5, dpi = 300)

# Fig 3.2: Seasonal precipitation contribution share (%)
p_share <- ggplot2::ggplot(seasonal_clim, ggplot2::aes(x = province, y = PREC_share_pct, fill = season)) +
  ggplot2::geom_col(width = 0.72, color = "#222222", linewidth = 0.25) +
  ggplot2::scale_fill_manual(values = c(DJF = "#2B6CB0", MAM = "#2F855A", JJA = "#DD6B20", SON = "#805AD5")) +
  ggplot2::labs(
    title = "Seasonal Precipitation Contribution Shares (1981-2025)",
    subtitle = "Percentage of total seasonal precipitation across nine provinces",
    x = "Province", y = "Contribution Share (%)", fill = "Season"
  ) +
  theme_pub +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))

fig2_path <- file.path(fig_dir, "Fig3_2_Seasonal_Precip_Shares_EN.png")
ggplot2::ggsave(fig2_path, p_share, width = 11.5, height = 6.5, dpi = 300)

# Fig 3.3: Annual temperature anomalies (1981-2025)
p_tanom <- ggplot2::ggplot(annual_anom, ggplot2::aes(x = year, y = T2M_anom_C, fill = T2M_anom_C >= 0)) +
  ggplot2::geom_col(width = 0.8, show.legend = FALSE) +
  ggplot2::geom_hline(yintercept = 0, color = "#111111", linewidth = 0.5) +
  ggplot2::scale_fill_manual(values = c("TRUE" = "#C53030", "FALSE" = "#2B6CB0")) +
  ggplot2::facet_wrap(~ province, ncol = 3) +
  ggplot2::labs(
    title = "Annual Mean Temperature Anomalies (1981-2025)",
    subtitle = "Departures from 1981-2025 provincial baseline (deg C)",
    x = "Year", y = "Temperature Anomaly (deg C)"
  ) +
  theme_pub

fig3_path <- file.path(fig_dir, "Fig3_3_Annual_Temp_Anomalies_EN.png")
ggplot2::ggsave(fig3_path, p_tanom, width = 13, height = 8.5, dpi = 300)

# Fig 3.4: Annual precipitation anomaly (%)
p_panom <- ggplot2::ggplot(annual_anom, ggplot2::aes(x = year, y = PREC_anom_pct, fill = PREC_anom_pct >= 0)) +
  ggplot2::geom_col(width = 0.8, show.legend = FALSE) +
  ggplot2::geom_hline(yintercept = 0, color = "#111111", linewidth = 0.5) +
  ggplot2::scale_fill_manual(values = c("TRUE" = "#2B6CB0", "FALSE" = "#B7791F")) +
  ggplot2::facet_wrap(~ province, ncol = 3) +
  ggplot2::labs(
    title = "Annual Precipitation Anomalies (1981-2025)",
    subtitle = "Percentage departure from 1981-2025 provincial mean precipitation (%)",
    x = "Year", y = "Precipitation Anomaly (%)"
  ) +
  theme_pub

fig4_path <- file.path(fig_dir, "Fig3_4_Annual_Precip_Anomalies_EN.png")
ggplot2::ggsave(fig4_path, p_panom, width = 13, height = 8.5, dpi = 300)

# 8) Open new folder and generated files in Windows / OS viewer
if (.Platform$OS.type == "windows") {
  shell.exec(stage3_dir)
  shell.exec(xlsx_out)
  shell.exec(fig1_path)
} else if (Sys.info()["sysname"] == "Darwin") {
  system2("open", stage3_dir)
}

message("Stage 3 complete. Folder: ", stage3_dir)