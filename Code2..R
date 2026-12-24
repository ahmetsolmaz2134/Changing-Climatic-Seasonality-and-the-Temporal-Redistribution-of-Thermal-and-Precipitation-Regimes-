# 02_qc_preprocessing.R
# Project: Changing Climatic Seasonality and the Temporal Redistribution
#          of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 2: QC audit, missing-rate calculation, daily/monthly/seasonal/annual aggregation

suppressPackageStartupMessages({
  library(dplyr)
  library(lubridate)
  library(openxlsx)
})

# 1) Load Stage 1 panel (interactive fallback for Windows/OneDrive safety)
default_rds <- file.path(
  path.expand("~"), "Desktop",
  "SE_Turkiye_Seasonality_1981_2025", "data_clean",
  "SE_Turkiye_POWER_1981_2025_panel.rds"
)

if (file.exists(default_rds)) {
  panel_raw <- readRDS(default_rds)
} else {
  message("Default RDS not found. Please select panel RDS/CSV file...")
  picked <- file.choose()
  panel_raw <- if (grepl("\\.rds$", picked, ignore.case = TRUE)) {
    readRDS(picked)
  } else {
    read.csv(picked, stringsAsFactors = FALSE)
  }
}

base_dir   <- dirname(dirname(if (file.exists(default_rds)) default_rds else picked))
dir_clean  <- file.path(base_dir, "data_clean")
dir_tables <- file.path(base_dir, "tables")
dir.create(dir_clean,  recursive = TRUE, showWarnings = FALSE)
dir.create(dir_tables, recursive = TRUE, showWarnings = FALSE)

req_vars <- c("T2M", "T2M_MAX", "T2M_MIN", "PRECTOTCORR")
expected_dates <- seq.Date(as.Date("1981-01-01"), as.Date("2025-12-31"), by = "day")
leap_years <- c(1984, 1988, 1992, 1996, 2000, 2004, 2008, 2012, 2016, 2020, 2024)

provinces <- sort(unique(panel_raw$province))
daily_list <- vector("list", length(provinces))
qc_rows    <- vector("list", length(provinces))
leap_rows  <- vector("list", length(provinces))

for (i in seq_along(provinces)) {
  pr <- provinces[i]
  df <- panel_raw %>%
    dplyr::filter(province == pr) %>%
    dplyr::mutate(date = as.Date(date)) %>%
    dplyr::arrange(date)
  
  # Duplicate & calendar continuity audit
  n_dup <- sum(duplicated(df$date))
  df <- df[!duplicated(df$date), ]
  
  cal <- data.frame(province = pr, date = expected_dates, stringsAsFactors = FALSE)
  df <- dplyr::left_join(cal, df, by = c("province", "date"))
  
  # Sentinel & physical validity checks
  for (v in req_vars) {
    df[[v]] <- as.numeric(df[[v]])
    df[[v]][!is.na(df[[v]]) & (df[[v]] <= -900 | is.infinite(df[[v]]))] <- NA_real_
  }
  
  inv_minmax <- !is.na(df$T2M_MIN) & !is.na(df$T2M_MAX) & (df$T2M_MIN > df$T2M_MAX)
  neg_prec   <- !is.na(df$PRECTOTCORR) & (df$PRECTOTCORR < 0)
  t_outlier  <- !is.na(df$T2M) & (df$T2M < -40 | df$T2M > 55)
  
  # Clean minor negative precipitation drift (-0.05 to 0 -> 0); keep extreme flags audited
  df$PRECTOTCORR_qc <- ifelse(!is.na(df$PRECTOTCORR) & df$PRECTOTCORR < 0 & df$PRECTOTCORR >= -0.05,
                              0, df$PRECTOTCORR)
  df$PRECTOTCORR_qc[!is.na(df$PRECTOTCORR_qc) & df$PRECTOTCORR_qc < 0] <- NA_real_
  
  df$year   <- lubridate::year(df$date)
  df$month  <- lubridate::month(df$date)
  df$doy    <- lubridate::yday(df$date)
  df$is_leap <- lubridate::leap_year(df$date)
  
  # Meteorological season (DJF assigned to December's year for Dec, Jan/Feb stay in their year;
  # also keep season_year so DJF forms a single winter cohort)
  df$season <- dplyr::case_when(
    df$month %in% c(12, 1, 2) ~ "DJF",
    df$month %in% c(3, 4, 5)  ~ "MAM",
    df$month %in% c(6, 7, 8)  ~ "JJA",
    TRUE                      ~ "SON"
  )
  df$season_year <- ifelse(df$month == 12, df$year + 1L, df$year)
  
  # Leap-year Feb 29 check
  feb29_df <- df %>% dplyr::filter(month == 2, day(date) == 29)
  leap_rows[[i]] <- data.frame(
    province = pr,
    expected_feb29 = length(leap_years),
    observed_feb29 = nrow(feb29_df),
    na_feb29_T2M   = sum(is.na(feb29_df$T2M)),
    na_feb29_PREC  = sum(is.na(feb29_df$PRECTOTCORR_qc)),
    stringsAsFactors = FALSE
  )
  
  n_tot <- nrow(df)
  qc_rows[[i]] <- data.frame(
    province         = pr,
    start_date       = as.character(min(df$date)),
    end_date         = as.character(max(df$date)),
    expected_days    = length(expected_dates),
    actual_days      = n_tot,
    missing_dates    = sum(!expected_dates %in% df$date),
    dup_dates_rm     = n_dup,
    na_T2M           = sum(is.na(df$T2M)),
    na_pct_T2M       = round(100 * sum(is.na(df$T2M)) / n_tot, 4),
    na_pct_T2M_MAX   = round(100 * sum(is.na(df$T2M_MAX)) / n_tot, 4),
    na_pct_T2M_MIN   = round(100 * sum(is.na(df$T2M_MIN)) / n_tot, 4),
    na_pct_PREC      = round(100 * sum(is.na(df$PRECTOTCORR_qc)) / n_tot, 4),
    flag_inv_minmax  = sum(inv_minmax),
    flag_neg_prec    = sum(neg_prec),
    flag_t_outlier   = sum(t_outlier),
    stringsAsFactors = FALSE
  )
  
  daily_list[[i]] <- df
}

daily_qc <- dplyr::bind_rows(daily_list) %>%
  dplyr::arrange(province, date)

qc_summary   <- dplyr::bind_rows(qc_rows)
leap_summary <- dplyr::bind_rows(leap_rows)

# 2) Monthly aggregation (require >= 25 valid days for means, >= 28 for precip sum)
monthly_df <- daily_qc %>%
  dplyr::group_by(province, year, month) %>%
  dplyr::summarise(
    n_days_T2M       = sum(!is.na(T2M)),
    n_days_PREC      = sum(!is.na(PRECTOTCORR_qc)),
    T2M_mean         = ifelse(n_days_T2M >= 25, mean(T2M, na.rm = TRUE), NA_real_),
    T2M_MAX_mean     = ifelse(sum(!is.na(T2M_MAX)) >= 25, mean(T2M_MAX, na.rm = TRUE), NA_real_),
    T2M_MIN_mean     = ifelse(sum(!is.na(T2M_MIN)) >= 25, mean(T2M_MIN, na.rm = TRUE), NA_real_),
    PREC_total_mm    = ifelse(n_days_PREC >= 28, sum(PRECTOTCORR_qc, na.rm = TRUE), NA_real_),
    rain_days_1mm    = sum(!is.na(PRECTOTCORR_qc) & PRECTOTCORR_qc >= 1.0),
    .groups = "drop"
  ) %>%
  dplyr::arrange(province, year, month)

# 3) Seasonal aggregation (complete 3-month seasons; filter to 1981-2025 season_year)
seasonal_df <- monthly_df %>%
  dplyr::mutate(
    season = dplyr::case_when(
      month %in% c(12, 1, 2) ~ "DJF",
      month %in% c(3, 4, 5)  ~ "MAM",
      month %in% c(6, 7, 8)  ~ "JJA",
      TRUE                   ~ "SON"
    ),
    season_year = ifelse(month == 12, year + 1L, year)
  ) %>%
  dplyr::filter(season_year >= 1981L, season_year <= 2025L) %>%
  dplyr::group_by(province, season_year, season) %>%
  dplyr::summarise(
    n_months_T2M    = sum(!is.na(T2M_mean)),
    n_months_PREC   = sum(!is.na(PREC_total_mm)),
    T2M_season_C    = ifelse(n_months_T2M == 3, mean(T2M_mean, na.rm = TRUE), NA_real_),
    T2M_MAX_season  = ifelse(sum(!is.na(T2M_MAX_mean)) == 3, mean(T2M_MAX_mean, na.rm = TRUE), NA_real_),
    T2M_MIN_season  = ifelse(sum(!is.na(T2M_MIN_mean)) == 3, mean(T2M_MIN_mean, na.rm = TRUE), NA_real_),
    PREC_season_mm  = ifelse(n_months_PREC == 3, sum(PREC_total_mm, na.rm = TRUE), NA_real_),
    .groups = "drop"
  ) %>%
  dplyr::arrange(province, season_year, season)

# 4) Annual aggregation (complete 12 months)
annual_df <- monthly_df %>%
  dplyr::group_by(province, year) %>%
  dplyr::summarise(
    n_months_T2M    = sum(!is.na(T2M_mean)),
    n_months_PREC   = sum(!is.na(PREC_total_mm)),
    T2M_annual_C    = ifelse(n_months_T2M == 12, mean(T2M_mean, na.rm = TRUE), NA_real_),
    T2M_MAX_annual  = ifelse(sum(!is.na(T2M_MAX_mean)) == 12, mean(T2M_MAX_mean, na.rm = TRUE), NA_real_),
    T2M_MIN_annual  = ifelse(sum(!is.na(T2M_MIN_mean)) == 12, mean(T2M_MIN_mean, na.rm = TRUE), NA_real_),
    PREC_annual_mm  = ifelse(n_months_PREC == 12, sum(PREC_total_mm, na.rm = TRUE), NA_real_),
    rain_days_1mm   = sum(rain_days_1mm, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  dplyr::arrange(province, year)

# 5) Save RDS & CSV datasets
saveRDS(daily_qc,    file.path(dir_clean, "daily_qc_1981_2025.rds"))
saveRDS(monthly_df,  file.path(dir_clean, "monthly_1981_2025.rds"))
saveRDS(seasonal_df, file.path(dir_clean, "seasonal_1981_2025.rds"))
saveRDS(annual_df,   file.path(dir_clean, "annual_1981_2025.rds"))

write.csv(monthly_df,  file.path(dir_clean, "monthly_1981_2025.csv"),  row.names = FALSE)
write.csv(seasonal_df, file.path(dir_clean, "seasonal_1981_2025.csv"), row.names = FALSE)
write.csv(annual_df,   file.path(dir_clean, "annual_1981_2025.csv"),   row.names = FALSE)

# 6) Export QC & summary workbook
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "QC_Missing_Rates")
openxlsx::writeData(wb, "QC_Missing_Rates", qc_summary)
openxlsx::addWorksheet(wb, "Leap_Year_Check")
openxlsx::writeData(wb, "Leap_Year_Check", leap_summary)
openxlsx::addWorksheet(wb, "Annual_Summary")
openxlsx::writeData(wb, "Annual_Summary", annual_df)
openxlsx::saveWorkbook(wb, file.path(dir_tables, "Stage2_QC_Aggregations_1981_2025.xlsx"), overwrite = TRUE)

message("Stage 2 complete. Outputs written to: ", dir_clean, " and ", dir_tables)