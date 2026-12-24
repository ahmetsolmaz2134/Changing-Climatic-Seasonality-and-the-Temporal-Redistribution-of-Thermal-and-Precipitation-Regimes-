# 06_trend_analysis.R
# Project: Changing Climatic Seasonality and the Temporal Redistribution
#          of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 6: Mann-Kendall, Lag-1 Autocorrelation, Modified MK (Hamed-Rao),
#          Sen's Slope (days/yr & days/dec, degC/yr, mm/yr), and Pettitt CP test

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(zoo)
  library(ggplot2)
  library(openxlsx)
})

# 1) Locate Stage 2 datasets (interactive fallback for Windows / OneDrive)
root_default <- file.path(
  path.expand("~"), "Desktop",
  "SE_Turkiye_Seasonality_1981_2025"
)
daily_path    <- file.path(root_default, "data_clean", "daily_qc_1981_2025.rds")
seasonal_path <- file.path(root_default, "data_clean", "seasonal_1981_2025.rds")

if (file.exists(daily_path) && file.exists(seasonal_path)) {
  daily_df    <- readRDS(daily_path)
  seasonal_df <- readRDS(seasonal_path)
  base_dir    <- root_default
} else {
  message("Select daily_qc_1981_2025.rds...")
  picked_d    <- file.choose()
  base_dir    <- dirname(dirname(picked_d))
  daily_df    <- readRDS(picked_d)
  seasonal_df <- readRDS(file.path(base_dir, "data_clean", "seasonal_1981_2025.rds"))
}

out_dir <- file.path(base_dir, "Stage6_Trend_Analysis_Outputs")
fig_dir <- file.path(out_dir, "figures_en")
tbl_dir <- file.path(out_dir, "tables_xlsx")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tbl_dir, recursive = TRUE, showWarnings = FALSE)

city_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
                "Mardin", "Siirt", "Sanliurfa", "Sirnak")

# 2) Statistical helper functions (ASCII-safe, self-contained)
calc_acf1 <- function(x) {
  x <- x[!is.na(x)]
  n <- length(x)
  if (n < 10) return(list(r1 = NA_real_, sig_ac = FALSE))
  r1 <- tryCatch(stats::acf(x, lag.max = 1, plot = FALSE)$acf[2], error = function(e) NA_real_)
  crit <- 1.96 / sqrt(n)
  list(r1 = as.numeric(r1), sig_ac = !is.na(r1) && abs(r1) > crit)
}

mk_mmk_sen <- function(x, yrs) {
  ok <- !is.na(x) & !is.na(yrs)
  x <- as.numeric(x[ok]); yrs <- as.numeric(yrs[ok])
  n <- length(x)
  if (n < 10) {
    return(list(n = n, tau = NA_real_, z_mk = NA_real_, p_mk = NA_real_,
                r1 = NA_real_, sig_ac = FALSE, z_mmk = NA_real_, p_mmk = NA_real_,
                sen_yr = NA_real_))
  }
  
  # Mann-Kendall S & tie-corrected variance
  diffs  <- outer(x, x, "-")
  tdiffs <- outer(yrs, yrs, "-")
  upper  <- upper.tri(diffs)
  s_val  <- sum(sign(diffs[upper]))
  tau    <- s_val / (n * (n - 1) / 2)
  
  ties  <- rle(sort(x))$lengths
  var_s <- (n * (n - 1) * (2 * n + 5) - sum(ties * (ties - 1) * (2 * ties + 5))) / 18
  z_mk  <- if (s_val > 0) (s_val - 1) / sqrt(var_s) else if (s_val < 0) (s_val + 1) / sqrt(var_s) else 0
  p_mk  <- 2 * (1 - pnorm(abs(z_mk)))
  
  # Sen's slope (per year)
  slopes <- diffs[upper] / tdiffs[upper]
  slopes <- slopes[is.finite(slopes)]
  sen_yr <- median(slopes, na.rm = TRUE)
  
  # Lag-1 autocorrelation & Hamed-Rao variance correction (MMK)
  ac <- calc_acf1(x)
  if (!is.na(ac$r1) && abs(ac$r1) > 0 && ac$sig_ac) {
    # Detrend series for rank autocorrelation
    x_dt <- x - sen_yr * (yrs - yrs[1])
    rk   <- rank(x_dt)
    max_lag <- min(n - 2L, 10L)
    acf_r <- stats::acf(rk, lag.max = max_lag, plot = FALSE)$acf[-1]
    lags  <- seq_len(length(acf_r))
    # Keep only significant lags for variance inflation factor
    crit_l <- 1.96 / sqrt(n)
    acf_r[abs(acf_r) <= crit_l] <- 0
    ns_corr <- 1 + (2 / (n * (n - 1) * (n - 2))) *
      sum((n - lags) * (n - lags - 1) * (n - lags - 2) * acf_r)
    ns_corr <- max(ns_corr, 0.25)
    var_mod <- var_s * ns_corr
    z_mmk   <- if (s_val > 0) (s_val - 1) / sqrt(var_mod) else if (s_val < 0) (s_val + 1) / sqrt(var_mod) else 0
    p_mmk   <- 2 * (1 - pnorm(abs(z_mmk)))
  } else {
    z_mmk <- z_mk
    p_mmk <- p_mk
  }
  
  list(n = n, tau = tau, z_mk = z_mk, p_mk = p_mk,
       r1 = ac$r1, sig_ac = ac$sig_ac, z_mmk = z_mmk, p_mmk = p_mmk,
       sen_yr = sen_yr)
}

pettitt_test <- function(x, yrs) {
  ok <- !is.na(x) & !is.na(yrs)
  x <- as.numeric(x[ok]); yrs <- as.numeric(yrs[ok])
  n <- length(x)
  if (n < 12) return(list(cp_year = NA_integer_, U_max = NA_real_, p_val = NA_real_))
  r <- rank(x)
  k_vals <- seq_len(n - 1L)
  U_t <- sapply(k_vals, function(t) 2 * sum(r[seq_len(t)]) - t * (n + 1))
  idx <- which.max(abs(U_t))
  K   <- max(abs(U_t))
  p_v <- min(1.0, 2 * exp((-6 * K^2) / (n^3 + n^2)))
  list(cp_year = as.integer(yrs[idx]), U_max = K, p_val = p_v)
}

# 3) Reconstruct thermal season & cumulative precipitation indicators from daily QC
daily_prep <- daily_df %>%
  dplyr::mutate(
    province = factor(province, levels = city_order),
    date     = as.Date(date),
    year     = lubridate::year(date),
    month    = lubridate::month(date),
    doy      = lubridate::yday(date),
    prec_qc  = ifelse(!is.na(PRECTOTCORR) & PRECTOTCORR < 0, 0, PRECTOTCORR)
  ) %>%
  dplyr::arrange(province, date) %>%
  dplyr::group_by(province) %>%
  dplyr::mutate(
    T2M_MA7 = zoo::rollapply(T2M, width = 7, FUN = mean, align = "center", fill = NA_real_, na.rm = TRUE)
  ) %>%
  dplyr::ungroup()

find_onset_doy <- function(doy, val, cond_fn, min_doy = 1L, max_doy = 365L, k = 5L) {
  idx <- which(doy >= min_doy & doy <= max_doy)
  if (length(idx) < k) return(NA_real_)
  ok <- cond_fn(val[idx]); ok[is.na(ok)] <- FALSE
  run_ok <- zoo::rollapply(ok, width = k, FUN = all, align = "left", fill = FALSE)
  hits <- which(run_ok)
  if (length(hits) == 0) return(NA_real_)
  as.numeric(doy[idx[hits[1]]])
}

find_offset_doy <- function(doy, val, cond_fn, min_doy = 180L, max_doy = 365L, k = 5L) {
  idx <- which(doy >= min_doy & doy <= max_doy)
  if (length(idx) < k) return(NA_real_)
  ok <- cond_fn(val[idx]); ok[is.na(ok)] <- FALSE
  run_ok <- zoo::rollapply(ok, width = k, FUN = all, align = "right", fill = FALSE)
  hits <- which(run_ok)
  if (length(hits) == 0) return(NA_real_)
  as.numeric(doy[idx[hits[length(hits)]]])
}

yrs_all <- sort(unique(daily_prep$year))
ind_rows <- list(); ptr <- 1L

for (pr in city_order) {
  sub_pr <- daily_prep[daily_prep$province == pr, ]
  for (yr in yrs_all) {
    sub_yr <- sub_pr[sub_pr$year == yr, ] %>% dplyr::arrange(doy)
    doy_v  <- sub_yr$doy; val_v <- sub_yr$T2M_MA7
    
    sp_on <- find_onset_doy(doy_v, val_v, function(x) x >= 10, 1L, 180L, 5L)
    su_on <- find_onset_doy(doy_v, val_v, function(x) x >= 22, 90L, 260L, 5L)
    su_en <- find_offset_doy(doy_v, val_v, function(x) x >= 22, 200L, 365L, 5L)
    au_on <- find_onset_doy(doy_v, val_v, function(x) x < 15, 210L, 365L, 5L)
    su_dur <- ifelse(!is.na(su_on) & !is.na(su_en) & su_en >= su_on, su_en - su_on + 1, NA_real_)
    win_dur <- sum(sub_yr$month %in% c(1, 2, 3, 11, 12) & !is.na(val_v) & val_v < 10)
    
    tot_p <- sum(sub_yr$prec_qc, na.rm = TRUE)
    if (is.na(tot_p) || tot_p <= 0) {
      p20 <- p50 <- p80 <- NA_real_
    } else {
      cs  <- cumsum(sub_yr$prec_qc) / tot_p
      p20 <- sub_yr$doy[which(cs >= 0.20)[1]]
      p50 <- sub_yr$doy[which(cs >= 0.50)[1]]
      p80 <- sub_yr$doy[which(cs >= 0.80)[1]]
    }
    
    ind_rows[[ptr]] <- data.frame(
      province = pr, year = yr,
      spring_onset = sp_on, summer_onset = su_on, summer_end = su_en,
      autumn_onset = au_on, summer_dur = su_dur, winter_dur = win_dur,
      p20_doy = p20, p50_doy = p50, p80_doy = p80,
      stringsAsFactors = FALSE
    )
    ptr <- ptr + 1L
  }
}

ind_df <- dplyr::bind_rows(ind_rows) %>%
  dplyr::mutate(province = factor(province, levels = city_order))

# Pivot seasonal T2M and PREC into wide columns per province-year
sea_wide_t <- seasonal_df %>%
  dplyr::select(province, year = season_year, season, T2M_season_C) %>%
  tidyr::pivot_wider(names_from = season, values_from = T2M_season_C, names_prefix = "T2M_")

sea_wide_p <- seasonal_df %>%
  dplyr::select(province, year = season_year, season, PREC_season_mm) %>%
  tidyr::pivot_wider(names_from = season, values_from = PREC_season_mm, names_prefix = "PREC_")

master_annual <- ind_df %>%
  dplyr::left_join(sea_wide_t, by = c("province", "year")) %>%
  dplyr::left_join(sea_wide_p, by = c("province", "year"))

# 4) Variable metadata & unit formatting
var_meta <- data.frame(
  var_code = c(
    "spring_onset", "summer_onset", "summer_end", "autumn_onset",
    "summer_dur", "winter_dur",
    "p20_doy", "p50_doy", "p80_doy",
    "T2M_DJF", "T2M_MAM", "T2M_JJA", "T2M_SON",
    "PREC_DJF", "PREC_MAM", "PREC_JJA", "PREC_SON"
  ),
  group = c(
    rep("Date_Duration", 9),
    rep("Seasonal_Temp", 4),
    rep("Seasonal_Precip", 4)
  ),
  unit_yr = c(
    rep("days/year", 9),
    rep("degC/year", 4),
    rep("mm/year", 4)
  ),
  label = c(
    "Spring Onset (DOY)", "Summer Onset (DOY)", "Summer End (DOY)", "Autumn Onset (DOY)",
    "Summer Duration (days)", "Winter Duration (days)",
    "P20 Precip DOY", "P50 Precip DOY", "P80 Precip DOY",
    "DJF Mean Temp", "MAM Mean Temp", "JJA Mean Temp", "SON Mean Temp",
    "DJF Total Precip", "MAM Total Precip", "JJA Total Precip", "SON Total Precip"
  ),
  stringsAsFactors = FALSE
)

# 5) Run MK, ACF1, MMK, Sen's Slope, and Pettitt for all 9 provinces x 17 variables
res_rows <- list(); r_ptr <- 1L
for (pr in city_order) {
  sub_df <- master_annual[master_annual$province == pr, ] %>% dplyr::arrange(year)
  for (v_i in seq_len(nrow(var_meta))) {
    vm  <- var_meta[v_i, ]
    vec <- sub_df[[vm$var_code]]
    st  <- mk_mmk_sen(vec, sub_df$year)
    pt  <- pettitt_test(vec, sub_df$year)
    
    sen_dec <- if (vm$group == "Date_Duration") round(st$sen_yr * 10, 2) else NA_real_
    sig_flag <- ifelse(!is.na(st$p_mmk) & st$p_mmk < 0.05, "Sig (p<0.05)",
                       ifelse(!is.na(st$p_mmk) & st$p_mmk < 0.10, "Marginal (p<0.10)", "NS"))
    
    res_rows[[r_ptr]] <- data.frame(
      province       = pr,
      group          = vm$group,
      variable       = vm$var_code,
      label          = vm$label,
      n_years        = st$n,
      acf1           = round(st$r1, 3),
      sig_acf1       = st$sig_ac,
      mk_tau         = round(st$tau, 3),
      mk_z           = round(st$z_mk, 3),
      mk_p           = round(st$p_mk, 4),
      mmk_z          = round(st$z_mmk, 3),
      mmk_p          = round(st$p_mmk, 4),
      sig_status     = sig_flag,
      sen_per_year   = round(st$sen_yr, 4),
      sen_per_decade = sen_dec,
      unit_per_year  = vm$unit_yr,
      pettitt_year   = pt$cp_year,
      pettitt_p      = round(pt$p_val, 4),
      stringsAsFactors = FALSE
    )
    r_ptr <- r_ptr + 1L
  }
}

trend_results <- dplyr::bind_rows(res_rows) %>%
  dplyr::mutate(province = factor(province, levels = city_order))

# 6) Export Excel workbook
xlsx_out <- file.path(tbl_dir, "Stage6_Trend_Analysis_1981_2025.xlsx")
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "All_Trends_Summary")
openxlsx::writeData(wb, "All_Trends_Summary", trend_results)
openxlsx::addWorksheet(wb, "Date_Duration_Trends")
openxlsx::writeData(wb, "Date_Duration_Trends", dplyr::filter(trend_results, group == "Date_Duration"))
openxlsx::addWorksheet(wb, "Seasonal_Temp_Trends")
openxlsx::writeData(wb, "Seasonal_Temp_Trends", dplyr::filter(trend_results, group == "Seasonal_Temp"))
openxlsx::addWorksheet(wb, "Seasonal_Precip_Trends")
openxlsx::writeData(wb, "Seasonal_Precip_Trends", dplyr::filter(trend_results, group == "Seasonal_Precip"))
openxlsx::addWorksheet(wb, "Master_Annual_Input")
openxlsx::writeData(wb, "Master_Annual_Input", master_annual)
openxlsx::saveWorkbook(wb, xlsx_out, overwrite = TRUE)

# 7) Publication-grade English figures (ASCII-safe)
theme_pub <- ggplot2::theme_bw(base_size = 11) +
  ggplot2::theme(
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#F2F4F7", color = "#333333"),
    strip.text = ggplot2::element_text(face = "bold", size = 10),
    plot.title = ggplot2::element_text(face = "bold", size = 13),
    plot.subtitle = ggplot2::element_text(size = 10, color = "#444444"),
    legend.position = "bottom"
  )

# Fig 6.1: Sen's slope heatmap for Date & Duration indicators (days/decade)
dd_df <- trend_results %>% dplyr::filter(group == "Date_Duration")
p_dd <- ggplot2::ggplot(dd_df, ggplot2::aes(x = label, y = province, fill = sen_per_decade)) +
  ggplot2::geom_tile(color = "white", linewidth = 0.55) +
  ggplot2::geom_text(
    ggplot2::aes(label = paste0(sprintf("%.1f", sen_per_decade), ifelse(mmk_p < 0.05, "*", ""))),
    size = 3.1
  ) +
  ggplot2::scale_fill_gradient2(low = "#2B6CB0", mid = "#F7FAFC", high = "#C53030", midpoint = 0) +
  ggplot2::labs(
    title = "Sen's Slope of Thermal & Precipitation Timing Indicators (1981-2025)",
    subtitle = "Units: days/decade (* indicates Modified Mann-Kendall p < 0.05)",
    x = "Indicator", y = "Province", fill = "days/decade"
  ) +
  theme_pub +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))

fig1_path <- file.path(fig_dir, "Fig6_1_Date_Duration_Sen_Heatmap_EN.png")
ggplot2::ggsave(fig1_path, p_dd, width = 12.5, height = 7, dpi = 300)

# Fig 6.2: Seasonal Temperature Sen's Slope (deg C / year)
st_df <- trend_results %>% dplyr::filter(group == "Seasonal_Temp")
p_st <- ggplot2::ggplot(st_df, ggplot2::aes(x = province, y = sen_per_year, fill = label)) +
  ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.78), width = 0.7) +
  ggplot2::geom_hline(yintercept = 0, color = "#111111", linewidth = 0.45) +
  ggplot2::labs(
    title = "Seasonal Mean Temperature Trends (Sen's Slope, 1981-2025)",
    subtitle = "Rate of change in deg C/year across nine provinces",
    x = "Province", y = "Sen's Slope (deg C/year)", fill = "Season"
  ) +
  theme_pub +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))

fig2_path <- file.path(fig_dir, "Fig6_2_Seasonal_Temp_Trends_EN.png")
ggplot2::ggsave(fig2_path, p_st, width = 11.5, height = 6.5, dpi = 300)

# Fig 6.3: Seasonal Precipitation Sen's Slope (mm / year)
sp_df <- trend_results %>% dplyr::filter(group == "Seasonal_Precip")
p_sp <- ggplot2::ggplot(sp_df, ggplot2::aes(x = province, y = sen_per_year, fill = label)) +
  ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.78), width = 0.7) +
  ggplot2::geom_hline(yintercept = 0, color = "#111111", linewidth = 0.45) +
  ggplot2::labs(
    title = "Seasonal Total Precipitation Trends (Sen's Slope, 1981-2025)",
    subtitle = "Rate of change in mm/year across nine provinces",
    x = "Province", y = "Sen's Slope (mm/year)", fill = "Season"
  ) +
  theme_pub +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))

fig3_path <- file.path(fig_dir, "Fig6_3_Seasonal_Precip_Trends_EN.png")
ggplot2::ggsave(fig3_path, p_sp, width = 11.5, height = 6.5, dpi = 300)

# Fig 6.4: Pettitt Change-Point Year distribution (Date & Duration, p < 0.10)
cp_df <- dd_df %>% dplyr::filter(!is.na(pettitt_year), pettitt_p < 0.10)
if (nrow(cp_df) > 0) {
  p_cp <- ggplot2::ggplot(cp_df, ggplot2::aes(x = pettitt_year, y = province, color = label)) +
    ggplot2::geom_point(size = 3.2, alpha = 0.9) +
    ggplot2::labs(
      title = "Pettitt Change-Point Years (Timing & Duration Indicators)",
      subtitle = "Detected abrupt shift years with Pettitt p < 0.10",
      x = "Change-Point Year", y = "Province", color = "Indicator"
    ) +
    theme_pub
  fig4_path <- file.path(fig_dir, "Fig6_4_Pettitt_ChangePoints_EN.png")
  ggplot2::ggsave(fig4_path, p_cp, width = 11.5, height = 6.5, dpi = 300)
}

# 8) Auto-open new folder, Excel workbook, and figures
if (.Platform$OS.type == "windows") {
  shell.exec(out_dir)
  shell.exec(xlsx_out)
  shell.exec(fig1_path)
  shell.exec(fig2_path)
  shell.exec(fig3_path)
  if (exists("fig4_path") && file.exists(fig4_path)) shell.exec(fig4_path)
} else if (Sys.info()["sysname"] == "Darwin") {
  system2("open", out_dir)
}

message("Stage 6 complete. Outputs saved to: ", out_dir)