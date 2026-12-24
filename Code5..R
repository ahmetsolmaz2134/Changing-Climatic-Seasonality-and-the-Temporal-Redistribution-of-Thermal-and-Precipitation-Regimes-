# 04b_thermal_threshold_diagnostics_and_sensitivity.R
# Project: Changing Climatic Seasonality and the Temporal Redistribution
#          of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 4b: Data-driven DOY quantile diagnostics, summer onset/offset, autumn
#           transition, winter duration, annual season lengths & threshold sensitivity

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(zoo)
  library(ggplot2)
  library(openxlsx)
})

# 1) Load daily QC dataset (interactive fallback for Windows / OneDrive)
root_default <- file.path(
  path.expand("~"), "Desktop",
  "SE_Turkiye_Seasonality_1981_2025"
)
daily_path <- file.path(root_default, "data_clean", "daily_qc_1981_2025.rds")

if (file.exists(daily_path)) {
  daily_df <- readRDS(daily_path)
  base_dir <- root_default
} else {
  message("Select daily_qc_1981_2025.rds...")
  picked   <- file.choose()
  base_dir <- dirname(dirname(picked))
  daily_df <- readRDS(picked)
}

out_dir  <- file.path(base_dir, "Stage4b_Thermal_Threshold_Sensitivity")
fig_dir  <- file.path(out_dir, "figures_en")
tbl_dir  <- file.path(out_dir, "tables_xlsx")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tbl_dir, recursive = TRUE, showWarnings = FALSE)

city_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
                "Mardin", "Siirt", "Sanliurfa", "Sirnak")

# 2) Data-driven diagnostics: DOY quantiles & seasonal temperature structure
daily_prep <- daily_df %>%
  dplyr::mutate(
    province = factor(province, levels = city_order),
    date     = as.Date(date),
    year     = lubridate::year(date),
    month    = lubridate::month(date),
    doy      = lubridate::yday(date)
  ) %>%
  dplyr::arrange(province, date) %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(
    T2M_MA7 = zoo::rollapply(T2M, width = 7, FUN = mean, align = "center", fill = NA_real_, na.rm = TRUE)
  ) %>%
  dplyr::ungroup()

doy_quantiles <- daily_prep %>%
  dplyr::group_by(province, doy) %>%
  dplyr::summarise(
    p10 = quantile(T2M_MA7, 0.10, na.rm = TRUE),
    p25 = quantile(T2M_MA7, 0.25, na.rm = TRUE),
    p50 = quantile(T2M_MA7, 0.50, na.rm = TRUE),
    p75 = quantile(T2M_MA7, 0.75, na.rm = TRUE),
    p90 = quantile(T2M_MA7, 0.90, na.rm = TRUE),
    .groups = "drop"
  )

# Candidate empirical thresholds per province (from warm-season P75 & cold-season P25)
emp_thresholds <- daily_prep %>%
  dplyr::group_by(province) %>%
  dplyr::summarise(
    q10_T2M = round(quantile(T2M_MA7, 0.10, na.rm = TRUE), 1),
    q25_T2M = round(quantile(T2M_MA7, 0.25, na.rm = TRUE), 1),
    q50_T2M = round(quantile(T2M_MA7, 0.50, na.rm = TRUE), 1),
    q75_T2M = round(quantile(T2M_MA7, 0.75, na.rm = TRUE), 1),
    q90_T2M = round(quantile(T2M_MA7, 0.90, na.rm = TRUE), 1),
    .groups = "drop"
  )

# 3) Helpers for persistent threshold onset/offset & continuous cold/winter runs
find_onset_doy <- function(doy, val, cond_fn, min_doy = 1L, max_doy = 365L, k = 5L) {
  idx <- which(doy >= min_doy & doy <= max_doy)
  if (length(idx) < k) return(NA_real_)
  ok <- cond_fn(val[idx])
  ok[is.na(ok)] <- FALSE
  run_ok <- zoo::rollapply(ok, width = k, FUN = all, align = "left", fill = FALSE)
  hits <- which(run_ok)
  if (length(hits) == 0) return(NA_real_)
  as.numeric(doy[idx[hits[1]]])
}

find_offset_doy <- function(doy, val, cond_fn, min_doy = 180L, max_doy = 365L, k = 5L) {
  idx <- which(doy >= min_doy & doy <= max_doy)
  if (length(idx) < k) return(NA_real_)
  ok <- cond_fn(val[idx])
  ok[is.na(ok)] <- FALSE
  run_ok <- zoo::rollapply(ok, width = k, FUN = all, align = "right", fill = FALSE)
  hits <- which(run_ok)
  if (length(hits) == 0) return(NA_real_)
  as.numeric(doy[idx[hits[length(hits)]]])
}

# Winter duration across hydrological winter (Nov-Mar spanning year-1 to year)
compute_winter_duration <- function(df_prov, w_thresh, k = 5L) {
  yrs <- sort(unique(df_prov$year))
  out <- vector("list", length(yrs))
  for (i in seq_along(yrs)) {
    yr <- yrs[i]
    win_df <- df_prov %>%
      dplyr::filter(
        (year == (yr - 1L) & month %in% c(11L, 12L)) |
          (year == yr & month %in% c(1L, 2L, 3L, 4L))
      ) %>%
      dplyr::arrange(date)
    
    cold_flag <- !is.na(win_df$T2M_MA7) & (win_df$T2M_MA7 < w_thresh)
    total_cold_days <- sum(cold_flag)
    
    # Longest persistent cold spell (runs of >= k days)
    rle_c <- rle(cold_flag)
    max_spell <- if (any(rle_c$values)) max(rle_c$lengths[rle_c$values]) else 0L
    spell_days_k <- if (any(rle_c$values)) sum(rle_c$lengths[rle_c$values & rle_c$lengths >= k]) else 0L
    
    out[[i]] <- data.frame(
      year = yr,
      winter_cold_days_lt = total_cold_days,
      winter_max_spell_days = max_spell,
      winter_persistent_days = spell_days_k,
      stringsAsFactors = FALSE
    )
  }
  dplyr::bind_rows(out)
}

# Run scenario grid (alternative thresholds)
scenarios <- data.frame(
  scenario    = c("Conservative_Cool", "Baseline_Balanced", "Warm_Strict"),
  summer_th   = c(20.0, 22.0, 25.0),
  autumn_th   = c(14.0, 15.0, 17.0),
  winter_th   = c(8.0,  10.0, 12.0),
  spring_th   = c(9.0,  10.0, 12.0),
  stringsAsFactors = FALSE
)

persist_k <- 5L
all_scen_rows <- list()
ptr <- 1L

for (s in seq_len(nrow(scenarios))) {
  sc <- scenarios[s, ]
  for (pr in city_order) {
    sub_pr <- daily_prep[daily_prep$province == pr, ]
    win_tbl <- compute_winter_duration(sub_pr, sc$winter_th, k = persist_k)
    yrs <- sort(unique(sub_pr$year))
    
    for (yr in yrs) {
      sub_yr <- sub_pr[sub_pr$year == yr, ]
      doy_v  <- sub_yr$doy
      val_v  <- sub_yr$T2M_MA7
      
      spring_on <- find_onset_doy(doy_v, val_v, function(x) x >= sc$spring_th, 1L, 180L, persist_k)
      summer_on <- find_onset_doy(doy_v, val_v, function(x) x >= sc$summer_th, 90L, 260L, persist_k)
      summer_en <- find_offset_doy(doy_v, val_v, function(x) x >= sc$summer_th, 200L, 365L, persist_k)
      autumn_tr <- find_onset_doy(doy_v, val_v, function(x) x <  sc$autumn_th, 210L, 365L, persist_k)
      winter_on <- find_onset_doy(doy_v, val_v, function(x) x <  sc$winter_th, 270L, 365L, persist_k)
      
      summer_len <- ifelse(!is.na(summer_on) & !is.na(summer_en) & summer_en >= summer_on,
                           summer_en - summer_on + 1, NA_real_)
      # Annual season lengths (partitioned non-overlapping approximations)
      spring_len <- ifelse(!is.na(spring_on) & !is.na(summer_on) & summer_on > spring_on,
                           summer_on - spring_on, NA_real_)
      autumn_len <- ifelse(!is.na(summer_en) & !is.na(winter_on) & winter_on > summer_en,
                           winter_on - summer_en, NA_real_)
      
      w_row <- win_tbl[win_tbl$year == yr, ]
      
      all_scen_rows[[ptr]] <- data.frame(
        scenario               = sc$scenario,
        province               = pr,
        year                   = yr,
        spring_onset_doy       = spring_on,
        summer_onset_doy       = summer_on,
        summer_end_doy         = summer_en,
        autumn_trans_doy       = autumn_tr,
        winter_onset_doy       = winter_on,
        summer_length_days     = summer_len,
        spring_length_days     = spring_len,
        autumn_length_days     = autumn_len,
        winter_cold_days       = w_row$winter_cold_days_lt[1],
        winter_max_spell_days  = w_row$winter_max_spell_days[1],
        winter_persist_days    = w_row$winter_persistent_days[1],
        stringsAsFactors = FALSE
      )
      ptr <- ptr + 1L
    }
  }
}

metrics_all <- dplyr::bind_rows(all_scen_rows) %>%
  dplyr::mutate(
    province = factor(province, levels = city_order),
    scenario = factor(scenario, levels = scenarios$scenario)
  )

# Scenario summary (mean, SD, NA count)
scenario_summary <- metrics_all %>%
  dplyr::group_by(scenario, province) %>%
  dplyr::summarise(
    mean_summer_onset  = round(mean(summer_onset_doy, na.rm = TRUE), 1),
    mean_summer_end    = round(mean(summer_end_doy, na.rm = TRUE), 1),
    mean_autumn_trans  = round(mean(autumn_trans_doy, na.rm = TRUE), 1),
    mean_summer_len    = round(mean(summer_length_days, na.rm = TRUE), 1),
    sd_summer_len      = round(sd(summer_length_days, na.rm = TRUE), 1),
    mean_winter_cold_d = round(mean(winter_cold_days, na.rm = TRUE), 1),
    na_summer_len      = sum(is.na(summer_length_days)),
    .groups = "drop"
  )

# Sensitivity deltas vs Baseline_Balanced
base_tbl <- scenario_summary %>%
  dplyr::filter(scenario == "Baseline_Balanced") %>%
  dplyr::select(province, base_on = mean_summer_onset, base_end = mean_summer_end,
                base_aut = mean_autumn_trans, base_len = mean_summer_len, base_win = mean_winter_cold_d)

sensitivity_deltas <- scenario_summary %>%
  dplyr::left_join(base_tbl, by = "province") %>%
  dplyr::mutate(
    delta_onset_days  = round(mean_summer_onset - base_on, 1),
    delta_end_days    = round(mean_summer_end - base_end, 1),
    delta_autumn_days = round(mean_autumn_trans - base_aut, 1),
    delta_len_days    = round(mean_summer_len - base_len, 1),
    delta_win_days    = round(mean_winter_cold_d - base_win, 1)
  )

# 4) Export Excel workbook
xlsx_out <- file.path(tbl_dir, "Stage4b_Threshold_Sensitivity_1981_2025.xlsx")
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "Empirical_Quantiles")
openxlsx::writeData(wb, "Empirical_Quantiles", emp_thresholds)
openxlsx::addWorksheet(wb, "Scenarios_Summary")
openxlsx::writeData(wb, "Scenarios_Summary", scenario_summary)
openxlsx::addWorksheet(wb, "Sensitivity_Deltas")
openxlsx::writeData(wb, "Sensitivity_Deltas", sensitivity_deltas)
openxlsx::addWorksheet(wb, "Annual_Metrics_All")
openxlsx::writeData(wb, "Annual_Metrics_All", metrics_all)
openxlsx::saveWorkbook(wb, xlsx_out, overwrite = TRUE)

# 5) Publication-grade English figures (ASCII-safe)
theme_pub <- ggplot2::theme_bw(base_size = 11) +
  ggplot2::theme(
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#F2F4F7", color = "#333333"),
    strip.text = ggplot2::element_text(face = "bold", size = 10),
    plot.title = ggplot2::element_text(face = "bold", size = 13),
    plot.subtitle = ggplot2::element_text(size = 10, color = "#444444"),
    legend.position = "bottom"
  )

# Fig 4b.1: DOY temperature envelope (P10-P90 ribbon + P50) with reference lines
p_env <- ggplot2::ggplot(doy_quantiles, ggplot2::aes(x = doy)) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = p10, ymax = p90), fill = "#BEE3F8", alpha = 0.65) +
  ggplot2::geom_ribbon(ggplot2::aes(ymin = p25, ymax = p75), fill = "#63B3ED", alpha = 0.55) +
  ggplot2::geom_line(ggplot2::aes(y = p50), color = "#1A365D", linewidth = 0.8) +
  ggplot2::geom_hline(yintercept = c(10, 15, 22), linetype = "dashed", color = "#C53030", linewidth = 0.55) +
  ggplot2::facet_wrap(~ province, ncol = 3) +
  ggplot2::labs(
    title = "Empirical Day-of-Year Temperature Envelopes (1981-2025)",
    subtitle = "7-day MA T2M ribbons (P10-P90, P25-P75, P50); dashed lines mark 10, 15, 22 deg C",
    x = "Day of Year (DOY)", y = "Temperature (deg C)"
  ) +
  theme_pub

fig1_path <- file.path(fig_dir, "Fig4b_1_DOY_Envelope_Thresholds_EN.png")
ggplot2::ggsave(fig1_path, p_env, width = 13, height = 8.5, dpi = 300)

# Fig 4b.2: Scenario sensitivity of mean thermal summer length
p_sens_len <- ggplot2::ggplot(scenario_summary, ggplot2::aes(x = province, y = mean_summer_len, fill = scenario)) +
  ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.78), width = 0.7) +
  ggplot2::scale_fill_manual(values = c(
    Conservative_Cool = "#3182CE",
    Baseline_Balanced = "#2F855A",
    Warm_Strict       = "#C53030"
  )) +
  ggplot2::labs(
    title = "Threshold Sensitivity: Mean Thermal Summer Length (1981-2025)",
    subtitle = "Comparison across Conservative (20 C), Baseline (22 C), and Strict (25 C) thresholds",
    x = "Province", y = "Mean Summer Length (days)", fill = "Scenario"
  ) +
  theme_pub +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))

fig2_path <- file.path(fig_dir, "Fig4b_2_Summer_Length_Sensitivity_EN.png")
ggplot2::ggsave(fig2_path, p_sens_len, width = 11.5, height = 6.5, dpi = 300)

# Fig 4b.3: Baseline annual summer onset, end, and autumn transition
base_ann <- metrics_all %>% dplyr::filter(scenario == "Baseline_Balanced")
base_long <- base_ann %>%
  dplyr::select(province, year, summer_onset_doy, summer_end_doy, autumn_trans_doy) %>%
  tidyr::pivot_longer(-c(province, year), names_to = "metric", values_to = "doy")

p_dates <- ggplot2::ggplot(base_long, ggplot2::aes(x = year, y = doy, color = metric)) +
  ggplot2::geom_line(linewidth = 0.7) +
  ggplot2::facet_wrap(~ province, ncol = 3) +
  ggplot2::labs(
    title = "Summer Onset, Offset, and Autumn Transition (Baseline Scenario)",
    subtitle = "Annual DOY trajectories across nine provinces (1981-2025)",
    x = "Year", y = "Day of Year (DOY)", color = "Metric"
  ) +
  theme_pub

fig3_path <- file.path(fig_dir, "Fig4b_3_Summer_Autumn_Dates_EN.png")
ggplot2::ggsave(fig3_path, p_dates, width = 13, height = 8.5, dpi = 300)

# Fig 4b.4: Hydrological winter cold-day duration (Nov-Apr)
p_win <- ggplot2::ggplot(base_ann, ggplot2::aes(x = year, y = winter_cold_days)) +
  ggplot2::geom_col(fill = "#2B6CB0", alpha = 0.75, width = 0.75) +
  ggplot2::geom_smooth(method = "lm", se = FALSE, color = "#1A202C", linewidth = 0.85) +
  ggplot2::facet_wrap(~ province, ncol = 3) +
  ggplot2::labs(
    title = "Hydrological Winter Cold-Day Duration (1981-2025)",
    subtitle = "Days with 7-day MA T2M < 10 deg C during Nov-Apr season",
    x = "Year", y = "Cold Days (days)"
  ) +
  theme_pub

fig4_path <- file.path(fig_dir, "Fig4b_4_Winter_Duration_EN.png")
ggplot2::ggsave(fig4_path, p_win, width = 13, height = 8.5, dpi = 300)

# 6) Auto-open new folder, Excel workbook, and primary figure
if (.Platform$OS.type == "windows") {
  shell.exec(out_dir)
  shell.exec(xlsx_out)
  shell.exec(fig1_path)
} else if (Sys.info()["sysname"] == "Darwin") {
  system2("open", out_dir)
}

message("Stage 4b complete. Folder: ", out_dir)