# 07_period_comparison.R
# Project: Changing Climatic Seasonality and the Temporal Redistribution
#          of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 7: Period comparison (1981-1995 vs 1996-2010 vs 2011-2025)
#          Mean, SD, ANOVA, Kruskal-Wallis, Tukey HSD & Pairwise Wilcoxon
#          Exports multi-sheet Excel + ALL 19 English 300-DPI figures (auto-open)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(zoo)
  library(ggplot2)
  library(openxlsx)
})

# 1) Load Stage 6 Master Annual Input if available, else rebuild from Stage 2
root_default <- file.path(
  path.expand("~"), "Desktop",
  "SE_Turkiye_Seasonality_1981_2025"
)
s6_xlsx <- file.path(
  root_default, "Stage6_Trend_Analysis_Outputs", "tables_xlsx",
  "Stage6_Trend_Analysis_1981_2025.xlsx"
)
daily_path    <- file.path(root_default, "data_clean", "daily_qc_1981_2025.rds")
seasonal_path <- file.path(root_default, "data_clean", "seasonal_1981_2025.rds")

city_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
                "Mardin", "Siirt", "Sanliurfa", "Sirnak")
period_order <- c("1981-1995", "1996-2010", "2011-2025")

if (file.exists(s6_xlsx)) {
  master_annual <- openxlsx::read.xlsx(s6_xlsx, sheet = "Master_Annual_Input")
  base_dir <- root_default
} else if (file.exists(daily_path) && file.exists(seasonal_path)) {
  base_dir    <- root_default
  daily_df    <- readRDS(daily_path)
  seasonal_df <- readRDS(seasonal_path)
  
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
  ind_df <- dplyr::bind_rows(ind_rows)
  sea_wide_t <- seasonal_df %>%
    dplyr::select(province, year = season_year, season, T2M_season_C) %>%
    tidyr::pivot_wider(names_from = season, values_from = T2M_season_C, names_prefix = "T2M_")
  sea_wide_p <- seasonal_df %>%
    dplyr::select(province, year = season_year, season, PREC_season_mm) %>%
    tidyr::pivot_wider(names_from = season, values_from = PREC_season_mm, names_prefix = "PREC_")
  master_annual <- ind_df %>%
    dplyr::left_join(sea_wide_t, by = c("province", "year")) %>%
    dplyr::left_join(sea_wide_p, by = c("province", "year"))
} else {
  message("Select Stage6_Trend_Analysis_1981_2025.xlsx...")
  picked <- file.choose()
  base_dir <- dirname(dirname(dirname(picked)))
  master_annual <- openxlsx::read.xlsx(picked, sheet = "Master_Annual_Input")
}

# Create dedicated Stage 7 output directory
out_dir <- file.path(base_dir, "Stage7_Period_Comparison_Outputs")
fig_dir <- file.path(out_dir, "figures_en")
tbl_dir <- file.path(out_dir, "tables_xlsx")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(tbl_dir, recursive = TRUE, showWarnings = FALSE)

master_annual <- master_annual %>%
  dplyr::mutate(
    province = factor(province, levels = city_order),
    period = dplyr::case_when(
      year >= 1981 & year <= 1995 ~ "1981-1995",
      year >= 1996 & year <= 2010 ~ "1996-2010",
      year >= 2011 & year <= 2025 ~ "2011-2025",
      TRUE ~ NA_character_
    ),
    period = factor(period, levels = period_order)
  ) %>%
  dplyr::filter(!is.na(period))

# 2) All 17 indicators to compare
var_meta <- data.frame(
  var_code = c(
    "summer_onset", "summer_end", "summer_dur", "winter_dur",
    "spring_onset", "autumn_onset",
    "T2M_DJF", "T2M_MAM", "T2M_JJA", "T2M_SON",
    "PREC_DJF", "PREC_MAM", "PREC_JJA", "PREC_SON",
    "p20_doy", "p50_doy", "p80_doy"
  ),
  group = c(
    rep("Thermal_Seasons", 6),
    rep("Seasonal_Temp", 4),
    rep("Seasonal_Precip", 4),
    rep("Precip_Timing", 3)
  ),
  label = c(
    "Summer Onset (DOY)", "Summer End (DOY)", "Summer Duration (days)", "Winter Duration (days)",
    "Spring Onset (DOY)", "Autumn Transition (DOY)",
    "DJF Mean Temp (deg C)", "MAM Mean Temp (deg C)", "JJA Mean Temp (deg C)", "SON Mean Temp (deg C)",
    "DJF Total Precip (mm)", "MAM Total Precip (mm)", "JJA Total Precip (mm)", "SON Total Precip (mm)",
    "P20 Precip Date (DOY)", "P50 Precip Date (DOY)", "P80 Precip Date (DOY)"
  ),
  y_unit = c(
    "DOY", "DOY", "Days", "Days", "DOY", "DOY",
    "deg C", "deg C", "deg C", "deg C",
    "mm", "mm", "mm", "mm",
    "DOY", "DOY", "DOY"
  ),
  stringsAsFactors = FALSE
)

# 3) Compute Period Mean & SD, ANOVA, Kruskal-Wallis, and Pairwise post-hoc tests
desc_rows <- list(); d_ptr <- 1L
test_rows <- list(); t_ptr <- 1L
post_rows <- list(); p_ptr <- 1L

for (pr in city_order) {
  sub_pr <- master_annual[master_annual$province == pr, ]
  for (vi in seq_len(nrow(var_meta))) {
    vm <- var_meta[vi, ]
    vec <- sub_pr[[vm$var_code]]
    df_t <- data.frame(val = as.numeric(vec), period = sub_pr$period) %>%
      dplyr::filter(!is.na(val), !is.na(period))
    
    # Descriptive stats per period
    p_stats <- df_t %>%
      dplyr::group_by(period) %>%
      dplyr::summarise(
        n    = dplyr::n(),
        mean = mean(val, na.rm = TRUE),
        sd   = sd(val, na.rm = TRUE),
        med  = median(val, na.rm = TRUE),
        .groups = "drop"
      )
    
    for (ri in seq_len(nrow(p_stats))) {
      desc_rows[[d_ptr]] <- data.frame(
        province = pr, group = vm$group, variable = vm$var_code, label = vm$label,
        period = as.character(p_stats$period[ri]),
        n = p_stats$n[ri],
        mean = round(p_stats$mean[ri], 2),
        sd = round(p_stats$sd[ri], 2),
        median = round(p_stats$med[ri], 2),
        stringsAsFactors = FALSE
      )
      d_ptr <- d_ptr + 1L
    }
    
    # Global tests (require at least 2 valid observations in each of 3 periods)
    grp_counts <- table(df_t$period)
    if (length(grp_counts) == 3 && all(grp_counts >= 2)) {
      # ANOVA
      aov_fit <- stats::aov(val ~ period, data = df_t)
      aov_sum <- summary(aov_fit)[[1]]
      f_val   <- as.numeric(aov_sum[1, "F value"])
      p_anova <- as.numeric(aov_sum[1, "Pr(>F)"])
      
      # Kruskal-Wallis
      kw_fit  <- stats::kruskal.test(val ~ period, data = df_t)
      kw_stat <- as.numeric(kw_fit$statistic)
      p_kw    <- as.numeric(kw_fit$p.value)
      
      # Delta (Period 3 minus Period 1)
      m1 <- p_stats$mean[p_stats$period == "1981-1995"]
      m3 <- p_stats$mean[p_stats$period == "2011-2025"]
      delta_3_1 <- if (length(m1) == 1 && length(m3) == 1) round(m3 - m1, 2) else NA_real_
      
      test_rows[[t_ptr]] <- data.frame(
        province = pr, group = vm$group, variable = vm$var_code, label = vm$label,
        delta_2011_minus_1981 = delta_3_1,
        anova_F = round(f_val, 3), anova_p = round(p_anova, 4),
        kw_H = round(kw_stat, 3), kw_p = round(p_kw, 4),
        sig_any_p05 = (!is.na(p_anova) && p_anova < 0.05) || (!is.na(p_kw) && p_kw < 0.05),
        stringsAsFactors = FALSE
      )
      t_ptr <- t_ptr + 1L
      
      # Pairwise comparisons when ANOVA or KW is significant (p < 0.05)
      if ((!is.na(p_anova) && p_anova < 0.05) || (!is.na(p_kw) && p_kw < 0.05)) {
        tuk <- stats::TukeyHSD(aov_fit)$period
        pw  <- suppressWarnings(stats::pairwise.wilcox.test(df_t$val, df_t$period, p.adjust.method = "bonferroni"))
        
        pairs <- rownames(tuk)
        for (pk in pairs) {
          parts <- strsplit(pk, "-")[[1]]
          p_w <- tryCatch(pw$p.value[parts[1], parts[2]], error = function(e) NA_real_)
          if (is.na(p_w)) {
            p_w <- tryCatch(pw$p.value[parts[2], parts[1]], error = function(e) NA_real_)
          }
          post_rows[[p_ptr]] <- data.frame(
            province = pr, group = vm$group, variable = vm$var_code, label = vm$label,
            comparison = pk,
            tukey_diff = round(as.numeric(tuk[pk, "diff"]), 2),
            tukey_p = round(as.numeric(tuk[pk, "p adj"]), 4),
            wilcox_bonf_p = ifelse(is.na(p_w), NA_real_, round(as.numeric(p_w), 4)),
            stringsAsFactors = FALSE
          )
          p_ptr <- p_ptr + 1L
        }
      }
    }
  }
}

desc_tbl <- dplyr::bind_rows(desc_rows) %>%
  dplyr::mutate(province = factor(province, levels = city_order),
                period = factor(period, levels = period_order))
test_tbl <- dplyr::bind_rows(test_rows) %>%
  dplyr::mutate(province = factor(province, levels = city_order))
post_tbl <- if (length(post_rows) > 0) dplyr::bind_rows(post_rows) else data.frame()

# 4) Export multi-sheet Excel workbook
xlsx_out <- file.path(tbl_dir, "Stage7_Period_Comparison_1981_2025.xlsx")
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "Period_Mean_SD")
openxlsx::writeData(wb, "Period_Mean_SD", desc_tbl)
openxlsx::addWorksheet(wb, "ANOVA_KruskalWallis")
openxlsx::writeData(wb, "ANOVA_KruskalWallis", test_tbl)
openxlsx::addWorksheet(wb, "Pairwise_PostHoc")
openxlsx::writeData(wb, "Pairwise_PostHoc", post_tbl)
openxlsx::saveWorkbook(wb, xlsx_out, overwrite = TRUE)

# 5) Publication-grade English figures: ALL 17 indicators + 2 summary heatmaps (19 total!)
theme_pub <- ggplot2::theme_bw(base_size = 11) +
  ggplot2::theme(
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#F2F4F7", color = "#333333"),
    strip.text = ggplot2::element_text(face = "bold", size = 9.5),
    plot.title = ggplot2::element_text(face = "bold", size = 13),
    plot.subtitle = ggplot2::element_text(size = 9.5, color = "#444444"),
    legend.position = "bottom"
  )

period_colors <- c("1981-1995" = "#3182CE", "1996-2010" = "#D69E2E", "2011-2025" = "#C53030")
fig_paths <- character(0)

for (vi in seq_len(nrow(var_meta))) {
  vm <- var_meta[vi, ]
  p_lbl <- test_tbl %>%
    dplyr::filter(variable == vm$var_code) %>%
    dplyr::mutate(
      ann = sprintf("ANOVA p=%.3f | KW p=%.3f", anova_p, kw_p),
      period = factor("1996-2010", levels = period_order)
    )
  
  p_box <- ggplot2::ggplot(master_annual, ggplot2::aes(x = period, y = .data[[vm$var_code]], fill = period)) +
    ggplot2::geom_boxplot(alpha = 0.78, outlier.size = 1.1, linewidth = 0.45) +
    ggplot2::stat_summary(fun = mean, geom = "point", shape = 18, size = 2.2, color = "#111111") +
    ggplot2::geom_text(
      data = p_lbl,
      ggplot2::aes(x = period, y = Inf, label = ann),
      vjust = 1.35, size = 2.65, color = "#1A202C", inherit.aes = FALSE
    ) +
    ggplot2::scale_fill_manual(values = period_colors) +
    ggplot2::facet_wrap(~ province, ncol = 3, scales = "free_y") +
    ggplot2::labs(
      title = paste0("Period Comparison: ", vm$label, " (1981-2025)"),
      subtitle = "Boxes: IQR & median; black diamond: mean | 1981-1995 vs. 1996-2010 vs. 2011-2025",
      x = "Period", y = vm$y_unit, fill = "Period"
    ) +
    theme_pub +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 20, hjust = 1))
  
  fname <- sprintf("Fig7_%02d_%s_EN.png", vi, vm$var_code)
  fpath <- file.path(fig_dir, fname)
  ggplot2::ggsave(fpath, p_box, width = 13, height = 8.5, dpi = 300)
  fig_paths <- c(fig_paths, fpath)
}

# Fig 7.18: Delta Heatmap (2011-2025 minus 1981-1995) for Thermal & Timing indicators
hm_time <- test_tbl %>% dplyr::filter(group %in% c("Thermal_Seasons", "Precip_Timing"))
p_hm1 <- ggplot2::ggplot(hm_time, ggplot2::aes(x = label, y = province, fill = delta_2011_minus_1981)) +
  ggplot2::geom_tile(color = "white", linewidth = 0.6) +
  ggplot2::geom_text(
    ggplot2::aes(label = paste0(sprintf("%.1f", delta_2011_minus_1981), ifelse(sig_any_p05, "*", ""))),
    size = 3.2
  ) +
  ggplot2::scale_fill_gradient2(low = "#2B6CB0", mid = "#F7FAFC", high = "#C53030", midpoint = 0) +
  ggplot2::labs(
    title = "Shift Magnitude: 2011-2025 minus 1981-1995 (Timing & Duration)",
    subtitle = "Units: days (* indicates ANOVA or Kruskal-Wallis p < 0.05)",
    x = "Indicator", y = "Province", fill = "Delta (days)"
  ) +
  theme_pub +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))

fp_hm1 <- file.path(fig_dir, "Fig7_18_Shift_Heatmap_Timing_Duration_EN.png")
ggplot2::ggsave(fp_hm1, p_hm1, width = 12.5, height = 7, dpi = 300)
fig_paths <- c(fig_paths, fp_hm1)

# Fig 7.19: Delta Heatmap (2011-2025 minus 1981-1995) for Seasonal Temp & Precip
hm_clim <- test_tbl %>% dplyr::filter(group %in% c("Seasonal_Temp", "Seasonal_Precip"))
p_hm2 <- ggplot2::ggplot(hm_clim, ggplot2::aes(x = label, y = province, fill = delta_2011_minus_1981)) +
  ggplot2::geom_tile(color = "white", linewidth = 0.6) +
  ggplot2::geom_text(
    ggplot2::aes(label = paste0(sprintf("%.1f", delta_2011_minus_1981), ifelse(sig_any_p05, "*", ""))),
    size = 3.2
  ) +
  ggplot2::scale_fill_gradient2(low = "#2B6CB0", mid = "#F7FAFC", high = "#C53030", midpoint = 0) +
  ggplot2::labs(
    title = "Shift Magnitude: 2011-2025 minus 1981-1995 (Seasonal T2M & Precip)",
    subtitle = "Units: deg C for temperature, mm for precipitation (* indicates ANOVA or KW p < 0.05)",
    x = "Indicator", y = "Province", fill = "Delta"
  ) +
  theme_pub +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))

fp_hm2 <- file.path(fig_dir, "Fig7_19_Shift_Heatmap_Seasonal_T_P_EN.png")
ggplot2::ggsave(fp_hm2, p_hm2, width = 12.5, height = 7, dpi = 300)
fig_paths <- c(fig_paths, fp_hm2)

# 6) Auto-open new folder, Excel workbook, and ALL 19 PNG figures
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

message("Stage 7 complete. Total figures exported: ", length(fig_paths))
message("Folder: ", out_dir)