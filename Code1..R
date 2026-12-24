# 01_fetch_power_qc.R
# Project: Changing Climatic Seasonality and the Temporal Redistribution
#          of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 1: NASA POWER daily download, per-province CSVs, merged panel, QC report

suppressPackageStartupMessages({
  library(httr)
  library(jsonlite)
  library(dplyr)
  library(lubridate)
  library(openxlsx)
})

# Output directories (ASCII-safe paths for Windows / OneDrive)
base_dir <- file.path(
  path.expand("~"),
  "Desktop",
  "SE_Turkiye_Seasonality_1981_2025"
)
dir_raw_city <- file.path(base_dir, "data_raw_by_province")
dir_clean    <- file.path(base_dir, "data_clean")
dir_tables   <- file.path(base_dir, "tables")

dir.create(dir_raw_city, recursive = TRUE, showWarnings = FALSE)
dir.create(dir_clean,    recursive = TRUE, showWarnings = FALSE)
dir.create(dir_tables,   recursive = TRUE, showWarnings = FALSE)

# 9 provinces of Southeastern Turkiye
provinces <- data.frame(
  province_code = c("ADI", "BAT", "DIY", "GAZ", "KIL", "MAR", "SII", "SAN", "SIR"),
  province      = c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
                    "Mardin", "Siirt", "Sanliurfa", "Sirnak"),
  lat           = c(37.7648, 37.8812, 37.9144, 37.0662, 36.7184,
                    37.3131, 37.9333, 37.1591, 37.5164),
  lon           = c(38.2786, 41.1351, 40.2306, 37.3833, 37.1147,
                    40.7436, 41.9500, 38.7969, 42.4611),
  stringsAsFactors = FALSE
)

start_date_str <- "19810101"
end_date_str   <- "20251231"
expected_dates <- seq.Date(as.Date("1981-01-01"), as.Date("2025-12-31"), by = "day")
req_vars       <- c("T2M", "T2M_MAX", "T2M_MIN", "PRECTOTCORR")

fetch_nasa_power <- function(name, lat, lon, start_d, end_d, retries = 3L) {
  url <- paste0(
    "https://power.larc.nasa.gov/api/temporal/daily/point",
    "?parameters=", paste(req_vars, collapse = ","),
    "&community=AG",
    "&longitude=", lon,
    "&latitude=", lat,
    "&start=", start_d,
    "&end=", end_d,
    "&format=JSON"
  )
  
  last_err <- NULL
  for (attempt in seq_len(retries)) {
    res <- tryCatch({
      resp <- httr::GET(url, httr::timeout(180))
      httr::stop_for_status(resp)
      txt <- httr::content(resp, as = "text", encoding = "UTF-8")
      jsonlite::fromJSON(txt)
    }, error = function(e) {
      last_err <<- e
      NULL
    })
    
    if (!is.null(res) && !is.null(res$properties$parameter)) {
      param <- res$properties$parameter
      missing_vars <- setdiff(req_vars, names(param))
      if (length(missing_vars) > 0) {
        stop("Missing variables for ", name, ": ", paste(missing_vars, collapse = ", "))
      }
      
      dates_chr <- names(param$T2M)
      df <- data.frame(
        province = name,
        date     = as.Date(dates_chr, format = "%Y%m%d"),
        T2M      = as.numeric(unlist(param$T2M, use.names = FALSE)),
        T2M_MAX  = as.numeric(unlist(param$T2M_MAX, use.names = FALSE)),
        T2M_MIN  = as.numeric(unlist(param$T2M_MIN, use.names = FALSE)),
        PRECTOTCORR = as.numeric(unlist(param$PRECTOTCORR, use.names = FALSE)),
        stringsAsFactors = FALSE
      )
      return(df)
    }
    
    message("Retry ", attempt, "/", retries, " for ", name, "...")
    Sys.sleep(3 * attempt)
  }
  
  stop("Failed to fetch NASA POWER data for ", name, ": ", conditionMessage(last_err))
}

panel_list <- vector("list", nrow(provinces))
qc_list    <- vector("list", nrow(provinces))

for (i in seq_len(nrow(provinces))) {
  pr <- provinces[i, ]
  message(sprintf("[%d/%d] Downloading %s (%.4f, %.4f)...",
                  i, nrow(provinces), pr$province, pr$lat, pr$lon))
  
  raw_df <- fetch_nasa_power(pr$province, pr$lat, pr$lon, start_date_str, end_date_str)
  
  # Enforce full 1981-01-01 to 2025-12-31 calendar (leap years included)
  calendar_df <- data.frame(
    province_code = pr$province_code,
    province      = pr$province,
    lat           = pr$lat,
    lon           = pr$lon,
    date          = expected_dates,
    stringsAsFactors = FALSE
  )
  
  dup_dates <- sum(duplicated(raw_df$date))
  raw_df <- raw_df[!duplicated(raw_df$date), ]
  
  df <- dplyr::left_join(calendar_df, raw_df[, c("date", req_vars)], by = "date")
  
  # Replace NASA POWER sentinel missing values (-999) with NA
  for (v in req_vars) {
    df[[v]][!is.na(df[[v]]) & df[[v]] <= -900] <- NA_real_
  }
  
  # Flag physical / range anomalies (without silently deleting for QC audit)
  flag_minmax   <- !is.na(df$T2M_MIN) & !is.na(df$T2M_MAX) & (df$T2M_MIN > df$T2M_MAX)
  flag_t2m_rng  <- !is.na(df$T2M_MIN) & !is.na(df$T2M_MAX) & !is.na(df$T2M) &
    (df$T2M < (df$T2M_MIN - 0.5) | df$T2M > (df$T2M_MAX + 0.5))
  flag_neg_prec <- !is.na(df$PRECTOTCORR) & (df$PRECTOTCORR < 0)
  
  df$year <- lubridate::year(df$date)
  df$doy  <- lubridate::yday(df$date)
  
  # 1) Save individual province CSV
  city_csv <- file.path(dir_raw_city, paste0(pr$province, "_POWER_1981_2025_daily.csv"))
  write.csv(df, city_csv, row.names = FALSE)
  
  # 2) Store QC metrics
  qc_list[[i]] <- data.frame(
    province_code   = pr$province_code,
    province        = pr$province,
    min_date        = as.character(min(df$date)),
    max_date        = as.character(max(df$date)),
    n_expected_days = length(expected_dates),
    n_actual_rows   = nrow(df),
    n_dup_dates     = dup_dates,
    na_T2M          = sum(is.na(df$T2M)),
    na_T2M_MAX      = sum(is.na(df$T2M_MAX)),
    na_T2M_MIN      = sum(is.na(df$T2M_MIN)),
    na_PRECTOTCORR  = sum(is.na(df$PRECTOTCORR)),
    flag_minmax     = sum(flag_minmax),
    flag_t2m_rng    = sum(flag_t2m_rng),
    flag_neg_prec   = sum(flag_neg_prec),
    mean_T2M_C      = round(mean(df$T2M, na.rm = TRUE), 2),
    mean_PREC_mm_yr = round(sum(df$PRECTOTCORR, na.rm = TRUE) / 45, 1),
    stringsAsFactors = FALSE
  )
  
  panel_list[[i]] <- df
}

# 3) Merge into unified database
panel_daily <- dplyr::bind_rows(panel_list) %>%
  dplyr::arrange(province, date)

qc_table <- dplyr::bind_rows(qc_list)

saveRDS(panel_daily, file.path(dir_clean, "SE_Turkiye_POWER_1981_2025_panel.rds"))
write.csv(panel_daily, file.path(dir_clean, "SE_Turkiye_POWER_1981_2025_panel.csv"), row.names = FALSE)

wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "QC_Summary")
openxlsx::writeData(wb, "QC_Summary", qc_table)
openxlsx::addWorksheet(wb, "Province_Coords")
openxlsx::writeData(wb, "Province_Coords", provinces)
openxlsx::saveWorkbook(wb, file.path(dir_tables, "Stage1_QC_Report_1981_2025.xlsx"), overwrite = TRUE)

message("Stage 1 complete.")
message("Per-province CSVs: ", dir_raw_city)
message("Merged database:   ", file.path(dir_clean, "SE_Turkiye_POWER_1981_2025_panel.rds"))
message("QC Excel report:   ", file.path(dir_tables, "Stage1_QC_Report_1981_2025.xlsx"))