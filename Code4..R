# 04_thermal_seasons.R
# Project: Changing Climatic Seasonality and the Temporal Redistribution
#          of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 4: Thermal season onset, offset, and duration (5-day & 7-day MA,
#          persistent threshold crossings, spring onset, Excel & English figures)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(zoo)
  library(ggplot2)
  library(openxlsx)
})

# 1) Locate Stage 2 daily QC dataset (interactive fallback)
root_default <- file.path(
  path.expand("~"), "Desktop",
  "SE_Turkiye_Seasonality_1981_2025"
)
daily_path <- file.path(root_default, "data_clean", "daily_qc_1981_2025.rds")

if (file.exists(daily_path)) {
  daily_df <- readRDS(daily_path)
  base_dir <- root_default
} else {
  message("Stage 2 daily_qc_1981_2025.rds not found. Select file...")
  picked   <- file.choose()
  base_dir <- dirname(dirname(picked))
  daily_df <- readRDS(picked)
}

# Create dedicated Stage 4 output folder
stage4_dir <- file.path(base_dir, "Stage4_Thermal_Seasons_Outputs")
fig_dir    <- file.path(stage4_dir, "figures_en")
tbl_dir    <- file.path(stage4_dir, "tables_xlsx")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tbl_dir, recursive = TRUE, showWarnings = FALSE)

city_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
                "Mardin", "Siirt", "Sanliurfa", "Sirnak")

# Thermal thresholds (deg C) & persistence rule (consecutive days)
thresh_spring <- 10.0   # Spring onset: sustained >= 10 C in first half of year
thresh_summer <- 22.0   # Summer onset/offset: sustained >= 22 C
thresh_autumn <- 15.0   # Autumn transition: sustained < 15 C after summer
thresh_winter <- 10.0   # Winter onset: sustained < 10 C in late year
persist_days  <- 5L     # Consecutive days required for persistent crossing

# Helper: first DOY where condition holds for k consecutive days after min_doy
find_onset_doy <- function(doy, val, cond_fn, min_doy = 1L, max_doy = 365L, k = 5L) {
  idx <- which(doy >= min_doy & doy <= max_doy)
  if (length(idx) < k) return(NA_real_)
  d_sub <- doy[idx]
  v_sub <- val[idx]
  ok    <- cond_fn(v_sub)
  ok[is.na(ok)] <- FALSE
  run_ok <- zoo::rollapply(ok, width = k, FUN = all, align = "left", fill = FALSE)
  hits <- which(run_ok)
  if (length(hits) == 0) return(NA_real_)
  as.numeric(d_sub[hits[1]])
}

# Helper: last DOY where condition holds for k consecutive days before max_doy
find_offset_doy <- function(doy, val, cond_fn, min_doy = 180L, max_doy = 365L, k = 5L) {
  idx <- which(doy >= min_doy & doy <= max_doy)
  if (length(idx) < k) return(NA_real_)
  d_sub <- doy[idx]
  v_sub <- val[idx]
  ok    <- cond_fn(v_sub)
  ok[is.na(ok)] <- FALSE
  run_ok <- zoo::rollapply(ok, width = k, FUN = all, align = "right", fill = FALSE)
  hits <- which(run_ok)
  if (length(hits) == 0) return(NA_real_)
  as.numeric(d_sub[hits[length(hits)]])
}

# Compute MA5 and MA7 per province across full continuous series
daily_ma <- daily_df %>%
  dplyr::mutate(
    province = factor(province, levels = city_order),
    date     = as.Date(date),
    year     = lubridate::year(date),
    doy      = lubridate::yday(date)
  ) %>%
  dplyr::arrange(province, date) %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(
    T2M_MA5 = zoo::rollapply(T2M, width = 5, FUN = mean, align = "center", fill = NA_real_, na.rm = TRUE),
    T2M_MA7 = zoo::rollapply(T2M, width = 7, FUN = mean, align = "center", fill = NA_real_, na.rm = TRUE)
  ) %>%
  dplyr::ungroup()

# Extract annual thermal season metrics for a chosen smoothing column (MA5 or MA7)
extract_seasons <- function(df, ma_col, label_ma) {
  years <- sort(unique(df$year))
  provs <- levels(df$province)
  out   <- vector("list", length(provs) * length(years))
  ptr   <- 1L
  
  for (pr in provs) {
    sub_pr <- df[df$province == pr, ]
    for (yr in years) {
      sub_yr <- sub_pr[sub_pr$year == yr, ]
      doy_v  <- sub_yr$doy
      val_v  <- sub_yr[[ma_col]]
      
      spring_onset <- find_onset_doy(doy_v, val_v, function(x) x >= thresh_spring,
                                     min_doy = 1L, max_doy = 180L, k = persist_days)
      summer_onset <- find_onset_doy(doy_v, val_v, function(x) x >= thresh_summer,
                                     min_doy = 90L, max_doy = 260L, k = persist_days)
      summer_end   <- find_offset_doy(doy_v, val_v, function(x) x >= thresh_summer,
                                      min_doy = 200L, max_doy = 365L, k = persist_days)
      autumn_onset <- find_onset_doy(doy_v, val_v, function(x) x < thresh_autumn,
                                     min_doy = 220L, max_doy = 365L, k = persist_days)
      winter_onset <- find_onset_doy(doy_v, val_v, function(x) x < thresh_winter,
                                     min_doy = 270L, max_doy = 365L, k = persist_days)
      
      summer_dur <- ifelse(!is.na(summer_onset) & !is.na(summer_end) & summer_end >= summer_onset,
                           summer_end - summer_onset + 1, NA_real_)
      cold_days_yr <- sum(!is.na(val_v) & val_v < thresh_winter)
      
      out[[ptr]] <- data.frame(
        ma_window        = label_ma,
        province         = pr,
        year             = yr,
        spring_onset_doy = spring_onset,
        summer_onset_doy = summer_onset,
        summer_end_doy   = summer_end,
        autumn_onset_doy = autumn_onset,
        winter_onset_doy = winter_onset,
        summer_dur_days  = summer_dur,
        cold_days_lt10C  = cold_days_yr,
        stringsAsFactors = FALSE
      )
      ptr <- ptr + 1L
    }
  }
  dplyr::bind_rows(out) %>%
    dplyr::mutate(province = factor(province, levels = city_order))
}

seasons_ma5 <- extract_seasons(daily_ma, "T2M_MA5", "MA5")
seasons_ma7 <- extract_seasons(daily_ma, "T2M_MA7", "MA7")
seasons_all <- dplyr::bind_rows(seasons_ma5, seasons_ma7)

# Period comparison (1981-1995 vs 1996-2010 vs 2011-2025) for MA7 primary series
seasons_ma7_period <- seasons_ma7 %>%
  dplyr::mutate(
    period = dplyr::case_when(
      year <= 1995 ~ "1981-1995",
      year <= 2010 ~ "1996-2010",
      TRUE         ~ "2011-2025"
    )
  ) %>%
  dplyr::group_by(province, period) %>%
  dplyr::summarise(
    mean_spring_doy = round(mean(spring_onset_doy, na.rm = TRUE), 1),
    mean_summer_on  = round(mean(summer_onset_doy, na.rm = TRUE), 1),
    mean_summer_end = round(mean(summer_end_doy, na.rm = TRUE), 1),
    mean_summer_dur = round(mean(summer_dur_days, na.rm = TRUE), 1),
    mean_autumn_doy = round(mean(autumn_onset_doy, na.rm = TRUE), 1),
    mean_winter_doy = round(mean(winter_onset_doy, na.rm = TRUE), 1),
    mean_cold_days  = round(mean(cold_days_lt10C, na.rm = TRUE), 1),
    .groups = "drop"
  )

# Sensitivity check: MA5 vs MA7 differences (mean & RMSE)
sensitivity_tbl <- seasons_ma5 %>%
  dplyr::inner_join(seasons_ma7, by = c("province", "year"), suffix = c("_MA5", "_MA7")) %>%
  dplyr::group_by(province) %>%
  dplyr::summarise(
    spring_diff_mean = round(mean(spring_onset_doy_MA5 - spring_onset_doy_MA7, na.rm = TRUE), 2),
    summer_on_diff   = round(mean(summer_onset_doy_MA5 - summer_onset_doy_MA7, na.rm = TRUE), 2),
    summer_dur_diff  = round(mean(summer_dur_days_MA5 - summer_dur_days_MA7, na.rm = TRUE), 2),
    winter_on_diff   = round(mean(winter_onset_doy_MA5 - winter_onset_doy_MA7, na.rm = TRUE), 2),
    .groups = "drop"
  )

# Export Excel workbook in new Stage 4 folder
xlsx_out <- file.path(tbl_dir, "Stage4_Thermal_Seasons_1981_2025.xlsx")
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "Thermal_Seasons_MA7")
openxlsx::writeData(wb, "Thermal_Seasons_MA7", seasons_ma7)
openxlsx::addWorksheet(wb, "Thermal_Seasons_MA5")
openxlsx::writeData(wb, "Thermal_Seasons_MA5", seasons_ma5)
openxlsx::addWorksheet(wb, "Period_Summary_MA7")
openxlsx::writeData(wb, "Period_Summary_MA7", seasons_ma7_period)
openxlsx::addWorksheet(wb, "MA5_vs_MA7_Sensitivity")
openxlsx::writeData(wb, "MA5_vs_MA7_Sensitivity", sensitivity_tbl)
openxlsx::saveWorkbook(wb, xlsx_out, overwrite = TRUE)

# Publication-grade English figures (ASCII-safe)
theme_pub <- ggplot2::theme_bw(base_size = 11) +
  ggplot2::theme(
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#F2F4F7", color = "#333333"),
    strip.text = ggplot2::element_text(face = "bold", size = 10),
    plot.title = ggplot2::element_text(face = "bold", size = 13),
    plot.subtitle = ggplot2::element_text(size = 10, color = "#444444"),
    legend.position = "bottom"
  )

# Fig 4.1: Spring onset DOY (MA7) with linear trend
p_spring <- ggplot2::ggplot(seasons_ma7, ggplot2::aes(x = year, y = spring_onset_doy)) +
  ggplot2::geom_line(color = "#2F855A", linewidth = 0.65, alpha = 0.85) +
  ggplot2::geom_point(color = "#2F855A", size = 1.3) +
  ggplot2::geom_smooth(method = "lm", se = TRUE, color = "#1A202C", linetype = "dashed", linewidth = 0.7) +
  ggplot2::facet_wrap(~ province, ncol = 3, scales = "free_y") +
  ggplot2::labs(
    title = "Spring Onset Day-of-Year Across Southeastern Turkiye (1981-2025)",
    subtitle = "Persistent 7-day MA T2M >= 10 deg C (5 consecutive days)",
    x = "Year", y = "Spring Onset (DOY)"
  ) +
  theme_pub

fig1_path <- file.path(fig_dir, "Fig4_1_Spring_Onset_DOY_EN.png")
ggplot2::ggsave(fig1_path, p_spring, width = 13, height = 8.5, dpi = 300)

# Fig 4.2: Summer onset, end, and duration (MA7)
p_summer_dur <- ggplot2::ggplot(seasons_ma7, ggplot2::aes(x = year, y = summer_dur_days)) +
  ggplot2::geom_col(fill = "#DD6B20", alpha = 0.75, width = 0.75) +
  ggplot2::geom_smooth(method = "lm", se = FALSE, color = "#9B2C2C", linewidth = 0.9) +
  ggplot2::facet_wrap(~ province, ncol = 3) +
  ggplot2::labs(
    title = "Thermal Summer Duration (1981-2025)",
    subtitle = "Number of days between persistent >= 22 deg C onset and offset (7-day MA)",
    x = "Year", y = "Summer Duration (days)"
  ) +
  theme_pub

fig2_path <- file.path(fig_dir, "Fig4_2_Summer_Duration_EN.png")
ggplot2::ggsave(fig2_path, p_summer_dur, width = 13, height = 8.5, dpi = 300)

# Fig 4.3: Multi-season transition calendar (Spring, Summer Onset/End, Autumn, Winter)
seasons_long <- seasons_ma7 %>%
  dplyr::select(province, year, spring_onset_doy, summer_onset_doy,
                summer_end_doy, autumn_onset_doy, winter_onset_doy) %>%
  tidyr::pivot_longer(
    cols = -c(province, year),
    names_to = "transition",
    values_to = "doy"
  ) %>%
  dplyr::mutate(
    transition = factor(
      transition,
      levels = c("spring_onset_doy", "summer_onset_doy", "summer_end_doy",
                 "autumn_onset_doy", "winter_onset_doy"),
      labels = c("Spring Onset", "Summer Onset", "Summer End", "Autumn Onset", "Winter Onset")
    )
  )

p_cal <- ggplot2::ggplot(seasons_long, ggplot2::aes(x = year, y = doy, color = transition)) +
  ggplot2::geom_line(linewidth = 0.7, alpha = 0.9) +
  ggplot2::facet_wrap(~ province, ncol = 3) +
  ggplot2::labs(
    title = "Annual Thermal Season Transition Dates (1981-2025)",
    subtitle = "Day-of-year (DOY) trajectories based on 7-day moving average T2M",
    x = "Year", y = "Day of Year (DOY)", color = "Transition"
  ) +
  theme_pub

fig3_path <- file.path(fig_dir, "Fig4_3_Thermal_Transitions_EN.png")
ggplot2::ggsave(fig3_path, p_cal, width = 13.5, height = 8.5, dpi = 300)

# Fig 4.4: MA5 vs MA7 sensitivity on summer duration
sens_plot_df <- seasons_all %>%
  dplyr::group_by(province, ma_window) %>%
  dplyr::summarise(mean_dur = mean(summer_dur_days, na.rm = TRUE), .groups = "drop")

p_sens <- ggplot2::ggplot(sens_plot_df, ggplot2::aes(x = province, y = mean_dur, fill = ma_window)) +
  ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.72), width = 0.65) +
  ggplot2::scale_fill_manual(values = c(MA5 = "#3182CE", MA7 = "#2C7A7B")) +
  ggplot2::labs(
    title = "Smoothing Sensitivity: 5-Day vs. 7-Day Moving Average Summer Duration",
    subtitle = "Mean thermal summer length (1981-2025) across nine provinces",
    x = "Province", y = "Mean Summer Duration (days)", fill = "Window"
  ) +
  theme_pub +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))

fig4_path <- file.path(fig_dir, "Fig4_4_MA5_vs_MA7_Sensitivity_EN.png")
ggplot2::ggsave(fig4_path, p_sens, width = 11.5, height = 6.5, dpi = 300)

# Open new folder, Excel workbook, and primary figure
if (.Platform$OS.type == "windows") {
  shell.exec(stage4_dir)
  shell.exec(xlsx_out)
  shell.exec(fig1_path)
} else if (Sys.info()["sysname"] == "Darwin") {
  system2("open", stage4_dir)
}

message("Stage 4 complete. Folder: ", stage4_dir)