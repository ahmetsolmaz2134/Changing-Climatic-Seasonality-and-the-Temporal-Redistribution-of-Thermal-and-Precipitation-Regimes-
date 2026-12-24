# 04c_all_thermal_figures.R
# Project: Changing Climatic Seasonality and the Temporal Redistribution
#          of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 4c: Complete thermal-season metrics, sensitivity tests, Excel workbook,
#           and ALL 10 publication-grade English figures (auto-open folder & PNGs)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(zoo)
  library(ggplot2)
  library(openxlsx)
})

# 1) Load Stage 2 daily QC dataset (interactive fallback for Windows / OneDrive)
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

out_dir <- file.path(base_dir, "Stage4c_All_Thermal_Figures")
fig_dir <- file.path(out_dir, "figures_en")
tbl_dir <- file.path(out_dir, "tables_xlsx")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tbl_dir, recursive = TRUE, showWarnings = FALSE)

city_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
                "Mardin", "Siirt", "Sanliurfa", "Sirnak")

# 2) Prepare daily series & moving averages (MA5, MA7)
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
    T2M_MA5 = zoo::rollapply(T2M, width = 5, FUN = mean, align = "center", fill = NA_real_, na.rm = TRUE),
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

# 3) Helpers for persistent threshold onset/offset & hydrological winter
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
    rle_c <- rle(cold_flag)
    
    out[[i]] <- data.frame(
      year = yr,
      winter_cold_days = sum(cold_flag),
      winter_max_spell = if (any(rle_c$values)) max(rle_c$lengths[rle_c$values]) else 0L,
      winter_persist_days = if (any(rle_c$values)) sum(rle_c$lengths[rle_c$values & rle_c$lengths >= k]) else 0L,
      stringsAsFactors = FALSE
    )
  }
  dplyr::bind_rows(out)
}

scenarios <- data.frame(
  scenario  = c("Conservative_Cool", "Baseline_Balanced", "Warm_Strict"),
  spring_th = c(9.0,  10.0, 12.0),
  summer_th = c(20.0, 22.0, 25.0),
  autumn_th = c(14.0, 15.0, 17.0),
  winter_th = c(8.0,  10.0, 12.0),
  stringsAsFactors = FALSE
)

persist_k <- 5L
rows_out  <- list()
ptr       <- 1L

for (s in seq_len(nrow(scenarios))) {
  sc <- scenarios[s, ]
  for (pr in city_order) {
    sub_pr  <- daily_prep[daily_prep$province == pr, ]
    win_tbl <- compute_winter_duration(sub_pr, sc$winter_th, k = persist_k)
    yrs     <- sort(unique(sub_pr$year))
    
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
      spring_trans_len <- ifelse(!is.na(spring_on) & !is.na(summer_on) & summer_on > spring_on,
                                 summer_on - spring_on, NA_real_)
      autumn_trans_len <- ifelse(!is.na(summer_en) & !is.na(autumn_tr) & autumn_tr >= summer_en,
                                 autumn_tr - summer_en + 1, NA_real_)
      post_summer_to_win <- ifelse(!is.na(summer_en) & !is.na(winter_on) & winter_on > summer_en,
                                   winter_on - summer_en, NA_real_)
      
      w_row <- win_tbl[win_tbl$year == yr, ]
      year_days <- nrow(sub_yr)
      other_days <- pmax(0, year_days -
                           ifelse(is.na(summer_len), 0, summer_len) -
                           w_row$winter_cold_days[1])
      
      rows_out[[ptr]] <- data.frame(
        scenario           = sc$scenario,
        province           = pr,
        year               = yr,
        spring_onset_doy   = spring_on,
        summer_onset_doy   = summer_on,
        summer_end_doy     = summer_en,
        autumn_trans_doy   = autumn_tr,
        winter_onset_doy   = winter_on,
        summer_length_days = summer_len,
        winter_cold_days   = w_row$winter_cold_days[1],
        winter_max_spell   = w_row$winter_max_spell[1],
        spring_trans_days  = spring_trans_len,
        autumn_trans_days  = autumn_trans_len,
        post_summer_win_d  = post_summer_to_win,
        transition_other_d = other_days,
        stringsAsFactors   = FALSE
      )
      ptr <- ptr + 1L
    }
  }
}

metrics_all <- dplyr::bind_rows(rows_out) %>%
  dplyr::mutate(
    province = factor(province, levels = city_order),
    scenario = factor(scenario, levels = scenarios$scenario)
  )

base_ann <- metrics_all %>% dplyr::filter(scenario == "Baseline_Balanced")

scenario_summary <- metrics_all %>%
  dplyr::group_by(scenario, province) %>%
  dplyr::summarise(
    mean_summer_onset  = round(mean(summer_onset_doy, na.rm = TRUE), 1),
    mean_summer_end    = round(mean(summer_end_doy, na.rm = TRUE), 1),
    mean_autumn_trans  = round(mean(autumn_trans_doy, na.rm = TRUE), 1),
    mean_summer_len    = round(mean(summer_length_days, na.rm = TRUE), 1),
    mean_winter_cold_d = round(mean(winter_cold_days, na.rm = TRUE), 1),
    mean_spring_tr_d   = round(mean(spring_trans_days, na.rm = TRUE), 1),
    mean_autumn_tr_d   = round(mean(autumn_trans_days, na.rm = TRUE), 1),
    .groups = "drop"
  )

# 4) Export Excel workbook
xlsx_out <- file.path(tbl_dir, "Stage4c_All_Thermal_Metrics_1981_2025.xlsx")
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "Baseline_Annual")
openxlsx::writeData(wb, "Baseline_Annual", base_ann)
openxlsx::addWorksheet(wb, "Scenarios_Summary")
openxlsx::writeData(wb, "Scenarios_Summary", scenario_summary)
openxlsx::addWorksheet(wb, "All_Scenarios_Annual")
openxlsx::writeData(wb, "All_Scenarios_Annual", metrics_all)
openxlsx::saveWorkbook(wb, xlsx_out, overwrite = TRUE)

# 5) Publication-grade English figures (ALL 10 figures, ASCII-safe)
theme_pub <- ggplot2::theme_bw(base_size = 11) +
  ggplot2::theme(
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#F2F4F7", color = "#333333"),
    strip.text = ggplot2::element_text(face = "bold", size = 10),
    plot.title = ggplot2::element_text(face = "bold", size = 13),
    plot.subtitle = ggplot2::element_text(size = 10, color = "#444444"),
    legend.position = "bottom"
  )

fig_paths <- character(0)
save_fig <- function(name, plot_obj, w = 13, h = 8.5) {
  p <- file.path(fig_dir, name)
  ggplot2::ggsave(p, plot_obj, width = w, height = h, dpi = 300)
  fig_paths <<- c(fig_paths, p)
}

# F01: Empirical DOY temperature envelope & thresholds
save_fig("F01_DOY_Envelope_Thresholds_EN.png",
         ggplot2::ggplot(doy_quantiles, ggplot2::aes(x = doy)) +
           ggplot2::geom_ribbon(ggplot2::aes(ymin = p10, ymax = p90), fill = "#BEE3F8", alpha = 0.65) +
           ggplot2::geom_ribbon(ggplot2::aes(ymin = p25, ymax = p75), fill = "#63B3ED", alpha = 0.55) +
           ggplot2::geom_line(ggplot2::aes(y = p50), color = "#1A365D", linewidth = 0.8) +
           ggplot2::geom_hline(yintercept = c(10, 15, 22), linetype = "dashed", color = "#C53030", linewidth = 0.55) +
           ggplot2::facet_wrap(~ province, ncol = 3) +
           ggplot2::labs(title = "Empirical DOY Temperature Envelopes (1981-2025)",
                         subtitle = "7-day MA T2M ribbons (P10-P90, P25-P75, P50); dashed lines: 10, 15, 22 deg C",
                         x = "Day of Year (DOY)", y = "Temperature (deg C)") +
           theme_pub
)

# F02: Summer onset DOY (Baseline)
save_fig("F02_Summer_Onset_DOY_EN.png",
         ggplot2::ggplot(base_ann, ggplot2::aes(x = year, y = summer_onset_doy)) +
           ggplot2::geom_line(color = "#DD6B20", linewidth = 0.7) +
           ggplot2::geom_point(color = "#DD6B20", size = 1.2) +
           ggplot2::geom_smooth(method = "lm", se = TRUE, color = "#1A202C", linetype = "dashed", linewidth = 0.65) +
           ggplot2::facet_wrap(~ province, ncol = 3, scales = "free_y") +
           ggplot2::labs(title = "Thermal Summer Onset Date (1981-2025)",
                         subtitle = "First persistent >= 22 deg C (5-day run, 7-day MA T2M)",
                         x = "Year", y = "Summer Onset (DOY)") +
           theme_pub
)

# F03: Summer end / offset DOY (Baseline)
save_fig("F03_Summer_End_DOY_EN.png",
         ggplot2::ggplot(base_ann, ggplot2::aes(x = year, y = summer_end_doy)) +
           ggplot2::geom_line(color = "#C53030", linewidth = 0.7) +
           ggplot2::geom_point(color = "#C53030", size = 1.2) +
           ggplot2::geom_smooth(method = "lm", se = TRUE, color = "#1A202C", linetype = "dashed", linewidth = 0.65) +
           ggplot2::facet_wrap(~ province, ncol = 3, scales = "free_y") +
           ggplot2::labs(title = "Thermal Summer End Date (1981-2025)",
                         subtitle = "Last persistent >= 22 deg C (5-day run, 7-day MA T2M)",
                         x = "Year", y = "Summer End (DOY)") +
           theme_pub
)

# F04: Autumn transition DOY (Baseline)
save_fig("F04_Autumn_Transition_DOY_EN.png",
         ggplot2::ggplot(base_ann, ggplot2::aes(x = year, y = autumn_trans_doy)) +
           ggplot2::geom_line(color = "#805AD5", linewidth = 0.7) +
           ggplot2::geom_point(color = "#805AD5", size = 1.2) +
           ggplot2::geom_smooth(method = "lm", se = TRUE, color = "#1A202C", linetype = "dashed", linewidth = 0.65) +
           ggplot2::facet_wrap(~ province, ncol = 3, scales = "free_y") +
           ggplot2::labs(title = "Autumn Transition Date (1981-2025)",
                         subtitle = "First persistent < 15 deg C after summer (5-day run, 7-day MA T2M)",
                         x = "Year", y = "Autumn Transition (DOY)") +
           theme_pub
)

# F05: Summer duration (Baseline)
save_fig("F05_Summer_Duration_EN.png",
         ggplot2::ggplot(base_ann, ggplot2::aes(x = year, y = summer_length_days)) +
           ggplot2::geom_col(fill = "#DD6B20", alpha = 0.78, width = 0.75) +
           ggplot2::geom_smooth(method = "lm", se = FALSE, color = "#7B341E", linewidth = 0.9) +
           ggplot2::facet_wrap(~ province, ncol = 3) +
           ggplot2::labs(title = "Thermal Summer Duration (1981-2025)",
                         subtitle = "Days between persistent >= 22 deg C onset and offset",
                         x = "Year", y = "Summer Duration (days)") +
           theme_pub
)

# F06: Winter cold-day duration (Nov-Apr)
save_fig("F06_Winter_Duration_EN.png",
         ggplot2::ggplot(base_ann, ggplot2::aes(x = year, y = winter_cold_days)) +
           ggplot2::geom_col(fill = "#2B6CB0", alpha = 0.78, width = 0.75) +
           ggplot2::geom_smooth(method = "lm", se = FALSE, color = "#1A365D", linewidth = 0.9) +
           ggplot2::facet_wrap(~ province, ncol = 3) +
           ggplot2::labs(title = "Hydrological Winter Duration (1981-2025)",
                         subtitle = "Days with 7-day MA T2M < 10 deg C during Nov-Apr",
                         x = "Year", y = "Cold Days (days)") +
           theme_pub
)

# F07: Spring & autumn transition lengths
tr_long <- base_ann %>%
  dplyr::select(province, year, spring_trans_days, autumn_trans_days) %>%
  tidyr::pivot_longer(-c(province, year), names_to = "transition", values_to = "days") %>%
  dplyr::mutate(transition = ifelse(transition == "spring_trans_days", "Spring Transition", "Autumn Transition"))

save_fig("F07_Transition_Durations_EN.png",
         ggplot2::ggplot(tr_long, ggplot2::aes(x = year, y = days, color = transition)) +
           ggplot2::geom_line(linewidth = 0.7) +
           ggplot2::facet_wrap(~ province, ncol = 3, scales = "free_y") +
           ggplot2::labs(title = "Spring and Autumn Transition Durations (1981-2025)",
                         subtitle = "Interval lengths between thermal thresholds (7-day MA T2M)",
                         x = "Year", y = "Duration (days)", color = "Transition") +
           theme_pub
)

# F08: Annual thermal regime composition (stacked bar by period)
comp_df <- base_ann %>%
  dplyr::mutate(period = dplyr::case_when(
    year <= 1995 ~ "1981-1995",
    year <= 2010 ~ "1996-2010",
    TRUE         ~ "2011-2025"
  )) %>%
  dplyr::group_by(province, period) %>%
  dplyr::summarise(
    Summer = mean(summer_length_days, na.rm = TRUE),
    Winter = mean(winter_cold_days, na.rm = TRUE),
    Transition_Other = mean(transition_other_d, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  tidyr::pivot_longer(-c(province, period), names_to = "regime", values_to = "days")

save_fig("F08_Annual_Season_Composition_EN.png",
         ggplot2::ggplot(comp_df, ggplot2::aes(x = period, y = days, fill = regime)) +
           ggplot2::geom_col(position = "stack", width = 0.68) +
           ggplot2::scale_fill_manual(values = c(Summer = "#DD6B20", Winter = "#2B6CB0", Transition_Other = "#68D391")) +
           ggplot2::facet_wrap(~ province, ncol = 3) +
           ggplot2::labs(title = "Annual Thermal Regime Partition by Period",
                         subtitle = "Mean days of summer, cold-season winter (<10 C), and remaining transition days",
                         x = "Period", y = "Mean Days per Year", fill = "Regime") +
           theme_pub
)

# F09: Sensitivity of mean summer length across thresholds
save_fig("F09_Summer_Length_Sensitivity_EN.png",
         ggplot2::ggplot(scenario_summary, ggplot2::aes(x = province, y = mean_summer_len, fill = scenario)) +
           ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.78), width = 0.7) +
           ggplot2::scale_fill_manual(values = c(Conservative_Cool = "#3182CE", Baseline_Balanced = "#2F855A", Warm_Strict = "#C53030")) +
           ggplot2::labs(title = "Threshold Sensitivity: Mean Thermal Summer Length",
                         subtitle = "Conservative (20 C), Baseline (22 C), and Strict (25 C) thresholds",
                         x = "Province", y = "Mean Summer Length (days)", fill = "Scenario") +
           theme_pub + ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1)),
         w = 11.5, h = 6.5
)

# F10: Sensitivity of autumn transition DOY across thresholds
save_fig("F10_Autumn_Transition_Sensitivity_EN.png",
         ggplot2::ggplot(scenario_summary, ggplot2::aes(x = province, y = mean_autumn_trans, fill = scenario)) +
           ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.78), width = 0.7) +
           ggplot2::scale_fill_manual(values = c(Conservative_Cool = "#805AD5", Baseline_Balanced = "#2B6CB0", Warm_Strict = "#D69E2E")) +
           ggplot2::labs(title = "Threshold Sensitivity: Mean Autumn Transition Date",
                         subtitle = "Comparison across 14 C, 15 C, and 17 C autumn thresholds",
                         x = "Province", y = "Mean Autumn Transition (DOY)", fill = "Scenario") +
           theme_pub + ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1)),
         w = 11.5, h = 6.5
)

# 6) Open folder, Excel workbook, and ALL generated PNG figures
if (.Platform$OS.type == "windows") {
  shell.exec(out_dir)
  shell.exec(xlsx_out)
  for (fp in fig_paths) {
    shell.exec(fp)
    Sys.sleep(0.25)
  }
} else if (Sys.info()["sysname"] == "Darwin") {
  system2("open", out_dir)
}

message("Stage 4c complete. Total figures generated: ", length(fig_paths), " in ", fig_dir)