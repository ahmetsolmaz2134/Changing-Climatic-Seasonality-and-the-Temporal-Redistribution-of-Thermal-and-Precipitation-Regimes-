# 07_period_comparison_academic.R
# Title: Changing Climatic Seasonality and the Temporal Redistribution
#        of Thermal and Precipitation Regimes in Southeastern Turkiye (1981-2025)
# Stage 7 (Academic Edition): Multi-period regime comparison (1981-1995,
#        1996-2010, 2011-2025) with ANOVA, eta-sq, Kruskal-Wallis, epsilon-sq,
#        Tukey HSD (95% CI), Bonferroni Wilcoxon, XLSX + ALL 19 figures (PNG/PDF)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(zoo)
  library(ggplot2)
  library(openxlsx)
})

# 1) Input resolution (Stage 6 workbook or Stage 2 RDS fallback)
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

city_order   <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis",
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
      sp_on  <- find_onset_doy(doy_v, val_v, function(x) x >= 10, 1L, 180L, 5L)
      su_on  <- find_onset_doy(doy_v, val_v, function(x) x >= 22, 90L, 260L, 5L)
      su_en  <- find_offset_doy(doy_v, val_v, function(x) x >= 22, 200L, 365L, 5L)
      au_on  <- find_onset_doy(doy_v, val_v, function(x) x < 15,  210L, 365L, 5L)
      su_dur <- ifelse(!is.na(su_on) & !is.na(su_en) & su_en >= su_on, su_en - su_on + 1, NA_real_)
      win_dur <- sum(sub_yr$month %in% c(1, 2, 3, 11, 12) & !is.na(val_v) & val_v < 10)
      tot_p  <- sum(sub_yr$prec_qc, na.rm = TRUE)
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
  picked <- file.choose()
  base_dir <- dirname(dirname(dirname(picked)))
  master_annual <- openxlsx::read.xlsx(picked, sheet = "Master_Annual_Input")
}

# 2) Output folders (PNG 300 DPI + vector PDF + XLSX)
out_dir <- file.path(base_dir, "Stage7_Period_Comparison_Academic")
fig_png <- file.path(out_dir, "figures_png_300dpi")
fig_pdf <- file.path(out_dir, "figures_pdf_vector")
tbl_dir <- file.path(out_dir, "tables_xlsx")
dir.create(fig_png, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_pdf, recursive = TRUE, showWarnings = FALSE)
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

sig_stars <- function(p) {
  ifelse(is.na(p), "",
         ifelse(p < 0.001, "***",
                ifelse(p < 0.01,  "**",
                       ifelse(p < 0.05,  "*", "ns"))))
}

# 3) Statistical inference: Mean/SD, ANOVA (eta-sq), Kruskal-Wallis (epsilon-sq), Post-hoc
desc_rows <- list(); d_ptr <- 1L
test_rows <- list(); t_ptr <- 1L
post_rows <- list(); p_ptr <- 1L

for (pr in city_order) {
  sub_pr <- master_annual[master_annual$province == pr, ]
  for (vi in seq_len(nrow(var_meta))) {
    vm <- var_meta[vi, ]
    df_t <- data.frame(
      val = as.numeric(sub_pr[[vm$var_code]]),
      period = sub_pr$period
    ) %>% dplyr::filter(!is.na(val), !is.na(period))
    
    p_stats <- df_t %>%
      dplyr::group_by(period) %>%
      dplyr::summarise(
        n = dplyr::n(),
        mean = mean(val),
        sd = sd(val),
        iqr = IQR(val),
        median = median(val),
        .groups = "drop"
      )
    
    for (ri in seq_len(nrow(p_stats))) {
      desc_rows[[d_ptr]] <- data.frame(
        province = pr, group = vm$group, variable = vm$var_code, label = vm$label,
        period = as.character(p_stats$period[ri]),
        n = p_stats$n[ri],
        mean = round(p_stats$mean[ri], 2),
        sd = round(p_stats$sd[ri], 2),
        median = round(p_stats$median[ri], 2),
        iqr = round(p_stats$iqr[ri], 2),
        stringsAsFactors = FALSE
      )
      d_ptr <- d_ptr + 1L
    }
    
    grp_counts <- table(df_t$period)
    if (length(grp_counts) == 3 && all(grp_counts >= 2)) {
      aov_fit <- stats::aov(val ~ period, data = df_t)
      aov_tab <- summary(aov_fit)[[1]]
      ss_b    <- aov_tab[1, "Sum Sq"]
      ss_tot  <- sum(aov_tab[, "Sum Sq"])
      eta_sq  <- ifelse(ss_tot > 0, ss_b / ss_tot, NA_real_)
      f_val   <- as.numeric(aov_tab[1, "F value"])
      p_anova <- as.numeric(aov_tab[1, "Pr(>F)"])
      
      kw_fit  <- stats::kruskal.test(val ~ period, data = df_t)
      kw_stat <- as.numeric(kw_fit$statistic)
      p_kw    <- as.numeric(kw_fit$p.value)
      n_tot   <- nrow(df_t)
      eps_sq  <- ifelse(n_tot > 1, kw_stat / (n_tot - 1), NA_real_)
      
      m1 <- p_stats$mean[p_stats$period == "1981-1995"]
      m3 <- p_stats$mean[p_stats$period == "2011-2025"]
      delta_3_1 <- if (length(m1) == 1 && length(m3) == 1) round(m3 - m1, 2) else NA_real_
      
      test_rows[[t_ptr]] <- data.frame(
        province = pr, group = vm$group, variable = vm$var_code, label = vm$label,
        delta_p3_minus_p1 = delta_3_1,
        anova_F = round(f_val, 3), anova_p = round(p_anova, 4),
        anova_sig = sig_stars(p_anova), eta_sq = round(eta_sq, 3),
        kw_H = round(kw_stat, 3), kw_p = round(p_kw, 4),
        kw_sig = sig_stars(p_kw), epsilon_sq = round(eps_sq, 3),
        stringsAsFactors = FALSE
      )
      t_ptr <- t_ptr + 1L
      
      tuk <- stats::TukeyHSD(aov_fit)$period
      pw  <- suppressWarnings(stats::pairwise.wilcox.test(df_t$val, df_t$period, p.adjust.method = "bonferroni"))
      for (pk in rownames(tuk)) {
        parts <- strsplit(pk, "-")[[1]]
        p_w <- tryCatch(pw$p.value[parts[1], parts[2]], error = function(e) NA_real_)
        if (is.na(p_w)) p_w <- tryCatch(pw$p.value[parts[2], parts[1]], error = function(e) NA_real_)
        post_rows[[p_ptr]] <- data.frame(
          province = pr, group = vm$group, variable = vm$var_code, label = vm$label,
          comparison = pk,
          tukey_diff = round(as.numeric(tuk[pk, "diff"]), 2),
          tukey_lwr  = round(as.numeric(tuk[pk, "lwr"]), 2),
          tukey_upr  = round(as.numeric(tuk[pk, "upr"]), 2),
          tukey_p    = round(as.numeric(tuk[pk, "p adj"]), 4),
          wilcox_bonf_p = ifelse(is.na(p_w), NA_real_, round(as.numeric(p_w), 4)),
          stringsAsFactors = FALSE
        )
        p_ptr <- p_ptr + 1L
      }
    }
  }
}

desc_tbl <- dplyr::bind_rows(desc_rows) %>%
  dplyr::mutate(province = factor(province, levels = city_order),
                period = factor(period, levels = period_order))
test_tbl <- dplyr::bind_rows(test_rows) %>%
  dplyr::mutate(province = factor(province, levels = city_order))
post_tbl <- dplyr::bind_rows(post_rows)

# 4) Excel workbook export
xlsx_out <- file.path(tbl_dir, "Stage7_Period_Comparison_Academic_1981_2025.xlsx")
wb <- openxlsx::createWorkbook()
openxlsx::addWorksheet(wb, "Period_Summary_Mean_SD"); openxlsx::writeData(wb, "Period_Summary_Mean_SD", desc_tbl)
openxlsx::addWorksheet(wb, "Tests_Effect_Sizes");     openxlsx::writeData(wb, "Tests_Effect_Sizes", test_tbl)
openxlsx::addWorksheet(wb, "PostHoc_Tukey_Wilcoxon"); openxlsx::writeData(wb, "PostHoc_Tukey_Wilcoxon", post_tbl)
openxlsx::saveWorkbook(wb, xlsx_out, overwrite = TRUE)

# 5) Journal-grade theme & Okabe-Ito-inspired colorblind-safe palette
theme_journal <- ggplot2::theme_bw(base_size = 10.5) +
  ggplot2::theme(
    panel.grid.major = ggplot2::element_line(color = "#E6E8EB", linewidth = 0.35),
    panel.grid.minor = ggplot2::element_blank(),
    strip.background = ggplot2::element_rect(fill = "#ECEFF4", color = "#2E3440", linewidth = 0.6),
    strip.text = ggplot2::element_text(face = "bold", size = 9.5, color = "#2E3440"),
    plot.title = ggplot2::element_text(face = "bold", size = 12.5, color = "#111827"),
    plot.subtitle = ggplot2::element_text(size = 9.2, color = "#374151"),
    axis.text = ggplot2::element_text(color = "#1F2937"),
    legend.position = "bottom",
    legend.box.margin = ggplot2::margin(t = -4)
  )

pal_periods <- c("1981-1995" = "#0072B2", "1996-2010" = "#E69F00", "2011-2025" = "#D55E00")
fig_paths <- character(0)

save_both <- function(plot_obj, stem, w = 13.2, h = 8.6) {
  p_png <- file.path(fig_png, paste0(stem, ".png"))
  p_pdf <- file.path(fig_pdf, paste0(stem, ".pdf"))
  ggplot2::ggsave(p_png, plot_obj, width = w, height = h, dpi = 300)
  try(ggplot2::ggsave(p_pdf, plot_obj, width = w, height = h, device = cairo_pdf), silent = TRUE)
  fig_paths <<- c(fig_paths, p_png)
}

# ALL 17 indicator plots (Fig7_01 .. Fig7_17)
for (vi in seq_len(nrow(var_meta))) {
  vm <- var_meta[vi, ]
  ann_df <- test_tbl %>%
    dplyr::filter(variable == vm$var_code) %>%
    dplyr::mutate(
      lbl = sprintf("F=%.2f%s (eta2=%.2f) | H=%.2f%s",
                    anova_F, anova_sig, eta_sq, kw_H, kw_sig),
      period = factor("1996-2010", levels = period_order)
    )
  
  p_box <- ggplot2::ggplot(master_annual, ggplot2::aes(x = period, y = .data[[vm$var_code]], fill = period)) +
    ggplot2::geom_boxplot(alpha = 0.72, outlier.shape = 21, outlier.size = 1.6, linewidth = 0.45, color = "#1F2937") +
    ggplot2::stat_summary(fun = mean, geom = "point", shape = 23, size = 2.4, fill = "#FFFFFF", color = "#111827") +
    ggplot2::geom_text(
      data = ann_df,
      ggplot2::aes(x = period, y = Inf, label = lbl),
      vjust = 1.4, size = 2.55, color = "#111827", inherit.aes = FALSE
    ) +
    ggplot2::scale_fill_manual(values = pal_periods) +
    ggplot2::facet_wrap(~ province, ncol = 3, scales = "free_y") +
    ggplot2::labs(
      title = paste0("Multi-Period Regime Comparison: ", vm$label),
      subtitle = "1981-1995 vs. 1996-2010 vs. 2011-2025 | White diamond: mean; * p<0.05, ** p<0.01, *** p<0.001",
      x = "Climatological Sub-Period", y = vm$y_unit, fill = "Sub-Period"
    ) +
    theme_journal
  
  save_both(p_box, sprintf("Fig7_%02d_%s_Academic_EN", vi, vm$var_code))
}

# Fig7_18: Effect-size & shift heatmap (Timing & Duration)
hm1_df <- test_tbl %>% dplyr::filter(group %in% c("Thermal_Seasons", "Precip_Timing"))
p_hm1 <- ggplot2::ggplot(hm1_df, ggplot2::aes(x = label, y = province, fill = delta_p3_minus_p1)) +
  ggplot2::geom_tile(color = "#FFFFFF", linewidth = 0.7) +
  ggplot2::geom_text(
    ggplot2::aes(label = sprintf("%+.1f%s\n(e2=%.2f)", delta_p3_minus_p1, kw_sig, epsilon_sq)),
    size = 2.7, lineheight = 0.95
  ) +
  ggplot2::scale_fill_gradient2(low = "#0072B2", mid = "#F8FAFC", high = "#D55E00", midpoint = 0) +
  ggplot2::labs(
    title = "Sub-Period Shift Magnitude & Effect Size: Timing and Duration Indicators",
    subtitle = "Delta = (2011-2025) minus (1981-1995) in days; KW significance & epsilon-squared (e2) annotated",
    x = "Indicator", y = "Province", fill = "Delta (days)"
  ) +
  theme_journal +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 28, hjust = 1))
save_both(p_hm1, "Fig7_18_Shift_EffectSize_Timing_EN", w = 13.0, h = 7.4)

# Fig7_19: Effect-size & shift heatmap (Seasonal Temperature & Precipitation)
hm2_df <- test_tbl %>% dplyr::filter(group %in% c("Seasonal_Temp", "Seasonal_Precip"))
p_hm2 <- ggplot2::ggplot(hm2_df, ggplot2::aes(x = label, y = province, fill = delta_p3_minus_p1)) +
  ggplot2::geom_tile(color = "#FFFFFF", linewidth = 0.7) +
  ggplot2::geom_text(
    ggplot2::aes(label = sprintf("%+.1f%s\n(e2=%.2f)", delta_p3_minus_p1, kw_sig, epsilon_sq)),
    size = 2.7, lineheight = 0.95
  ) +
  ggplot2::scale_fill_gradient2(low = "#0072B2", mid = "#F8FAFC", high = "#D55E00", midpoint = 0) +
  ggplot2::labs(
    title = "Sub-Period Shift Magnitude & Effect Size: Seasonal Temperature & Precipitation",
    subtitle = "Delta = (2011-2025) minus (1981-1995) [deg C / mm]; KW significance & epsilon-squared (e2) annotated",
    x = "Indicator", y = "Province", fill = "Delta"
  ) +
  theme_journal +
  ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 28, hjust = 1))
save_both(p_hm2, "Fig7_19_Shift_EffectSize_Seasonal_EN", w = 13.0, h = 7.4)

# 6) Open folder, workbook, and all 19 PNG figures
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

message("Stage 7 Academic complete. Exported ", length(fig_paths), " figures to: ", out_dir)