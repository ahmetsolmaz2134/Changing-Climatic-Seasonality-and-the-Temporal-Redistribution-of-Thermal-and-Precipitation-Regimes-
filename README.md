# Changing Climatic Seasonality and the Temporal Redistribution of Thermal and Precipitation Regimes in Southeastern Türkiye (1981–2025)

**Author:** Ahmet Solmaz  
**Research Field:** Geography | Climatology | Climate Change | Hydroclimatology  
**Study Period:** 1981–2025  
**Study Region:** Southeastern Anatolia, Türkiye  
**Spatial Coverage:** Nine provinces  
**Primary Data Source:** NASA POWER  
**Programming Environment:** R  

---

## Abstract

Climate change involves more than changes in annual mean temperature and precipitation. It may also affect the temporal organization of climate by modifying the onset, cessation, and duration of thermal seasons and redistributing precipitation among seasons. These changes are particularly relevant in semi-arid and continental transition environments, where relatively small shifts in seasonal timing may have important implications for water availability, agricultural conditions, and environmental vulnerability.

This study investigates changes in climatic seasonality and the temporal redistribution of thermal and precipitation regimes across nine provinces of Southeastern Türkiye during 1981–2025. The study includes Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Siirt, Şanlıurfa, and Şırnak. Daily meteorological data retrieved from NASA POWER are used to derive annual and seasonal climatic indicators.

The analytical framework combines climatological characterization, moving-average-based thermal season identification, temperature-threshold sensitivity analysis, cumulative precipitation timing indicators, Mann–Kendall trend testing, Sen's slope estimation, Pettitt change-point analysis, period comparisons, and regional synthesis using principal component analysis.

The results indicate a spatially consistent warming signal. Seasonal temperature trends are positive in all nine provinces, with the strongest regional mean Sen's slope occurring in summer (+0.0560 °C/year), followed by autumn (+0.0489 °C/year), spring (+0.0410 °C/year), and winter (+0.0341 °C/year). Summer duration increases in all nine provinces between the first and last comparison periods, while winter duration decreases in all nine provinces. Summer temperature differences between 1981–1995 and 2011–2025 are positive and statistically significant in every province.

Precipitation trends are less spatially consistent. Positive regional mean slopes are observed in winter and spring, whereas summer and autumn show predominantly negative regional tendencies. However, most province-level precipitation trends are not statistically significant. The findings therefore suggest a clearer and more spatially coherent thermal transformation than precipitation transformation.

Overall, the study provides an integrated assessment of changing thermal seasonality and precipitation timing in Southeastern Türkiye.

---

## 1. Introduction

Climate change is commonly assessed through long-term variations in temperature and precipitation. However, annual averages alone may not adequately describe the full range of climatic transformation. The timing of seasonal transitions, the duration of warm and cold periods, and the distribution of precipitation throughout the year are also important characteristics of regional climate systems.

A region may experience substantial warming even when annual precipitation trends remain statistically weak. Similarly, the timing of rainfall accumulation may change without a clear trend in annual precipitation totals. These processes indicate that climate change should also be investigated through the temporal structure of climatic conditions.

Southeastern Türkiye provides an important geographical setting for such an investigation. The region exhibits substantial spatial differences in elevation, continentality, thermal conditions, and precipitation characteristics. These geographical contrasts may produce different local responses to regional climatic forcing.

This research examines whether the seasonal organization of climate has changed across nine provinces of Southeastern Türkiye between 1981 and 2025. The analysis focuses on three interconnected dimensions:

1. Changes in the magnitude and seasonal distribution of temperature.
2. Changes in the onset, cessation, and duration of thermal seasons.
3. Changes in seasonal precipitation characteristics and cumulative rainfall timing.

The main objective is to move beyond conventional annual climate trend analysis and investigate whether the temporal organization of the regional climate has undergone measurable transformation.

## 2. Research Questions

The study addresses the following questions:

1. Are seasonal temperatures increasing across the nine provinces?
2. Is summer beginning earlier and ending later?
3. Is the duration of summer increasing across the study region?
4. Are winter conditions becoming shorter?
5. Are spring and autumn transition dates changing?
6. Are seasonal precipitation regimes exhibiting consistent regional trends?
7. Is the timing of cumulative precipitation changing?
8. Are the observed changes spatially consistent or geographically differentiated?
9. Do the nine provinces exhibit distinct climatic characteristics in the multivariate regional comparison?

## 3. Study Area

The research covers nine provinces in Southeastern Türkiye.

| Province | Study region |
|---|---|
| Adıyaman | Southeastern Türkiye |
| Batman | Southeastern Türkiye |
| Diyarbakır | Southeastern Türkiye |
| Gaziantep | Southeastern Türkiye |
| Kilis | Southeastern Türkiye |
| Mardin | Southeastern Türkiye |
| Siirt | Southeastern Türkiye |
| Şanlıurfa | Southeastern Türkiye |
| Şırnak | Southeastern Türkiye |

The inclusion of all nine provinces enables a comparative assessment of regional climatic behavior and local differences in thermal and precipitation seasonality.

The geographical diversity of the region is important because climatic responses may vary according to elevation, topography, continentality, and local atmospheric conditions.

## 4. Data Sources and Variables

### 4.1. NASA POWER

Daily meteorological data were obtained from the NASA Prediction of Worldwide Energy Resources (POWER) database.

**Data portal:** https://power.larc.nasa.gov/

The study covers the period from 1 January 1981 to 31 December 2025.

NASA POWER provides gridded meteorological estimates. Therefore, the results represent the characteristics of the selected gridded data locations rather than direct measurements from conventional meteorological stations.

### 4.2. Meteorological Variables

| Variable | Description | Unit |
|---|---|---|
| T2M | Daily mean air temperature | °C |
| T2M_MAX | Daily maximum air temperature | °C |
| T2M_MIN | Daily minimum air temperature | °C |
| PRECTOTCORR | Corrected precipitation | mm/day |

Daily observations were used to derive annual, monthly, and seasonal indicators.

### 4.3. Analytical Periods

For the comparative analysis, the 45-year study period was divided into three consecutive intervals:

| Period | Years |
|---|---|
| P1 | 1981–1995 |
| P2 | 1996–2010 |
| P3 | 2011–2025 |

The difference between P3 and P1 is used to evaluate changes between the earliest and latest 15-year periods.

---

## 5. Methodological Framework

### 5.1. Climatological Baseline

Annual temperature and precipitation characteristics were summarized using descriptive statistics.

The calculations included:

- Mean temperature.
- Minimum and maximum annual mean temperature.
- Standard deviation.
- Coefficient of variation.
- Mean annual precipitation.
- Minimum and maximum annual precipitation.
- Precipitation standard deviation.
- Precipitation coefficient of variation.

The baseline analysis provides the reference framework for interpreting the subsequent seasonal and temporal results.

### 5.2. Thermal Season Identification

Thermal season indicators were derived using smoothed daily temperature series and sustained temperature-threshold conditions.

A seven-day moving average (MA7) was used as the principal smoothing configuration.

The main indicators included:

- Spring onset.
- Summer onset.
- Summer cessation.
- Autumn transition.
- Winter onset.
- Summer duration.
- Winter duration.
- Number of cold days below 10 °C.

Dates are expressed as day of year (DOY).

The MA7 configuration was also compared with MA5 to examine the sensitivity of the estimated seasonal dates to the smoothing procedure.

### 5.3. Threshold Sensitivity Analysis

Three threshold configurations were evaluated:

- Conservative_Cool
- Baseline_Balanced
- Warm_Strict

This comparison was designed to determine whether estimated summer duration changes substantially when alternative thermal threshold definitions are used.

The sensitivity analysis is important because thermal season estimates depend on the selected temperature thresholds and persistence criteria.

### 5.4. Precipitation Timing

Cumulative precipitation indicators were used to investigate the timing of annual rainfall accumulation.

The principal indicators were:

- P20: Date when 20% of annual precipitation has accumulated.
- P50: Date when 50% of annual precipitation has accumulated.
- P80: Date when 80% of annual precipitation has accumulated.

These indicators provide complementary information about the temporal distribution of rainfall.

### 5.5. Trend Analysis

The following statistical procedures were used to investigate temporal changes:

**Mann–Kendall test:** Used to evaluate monotonic trends in seasonal climatic indicators.

**Sen's slope estimator:** Used to quantify the magnitude and direction of temporal trends.

**Pettitt test:** Used to identify potential abrupt changes in time series.

**Autocorrelation diagnostics:** Considered to evaluate possible temporal dependence in the climate series.

Trend significance and trend magnitude are interpreted separately. A positive slope does not automatically imply statistical significance.

### 5.6. Period Comparison

The three 15-year periods were compared to assess differences between early, intermediate, and recent climatic conditions.

The principal comparison is:

\[
\Delta = P3-P1
\]

where P3 represents 2011–2025 and P1 represents 1981–1995.

ANOVA p-values and eta-squared (η²) effect sizes are reported for the supplied period-comparison results.

### 5.7. Regional Synthesis and PCA

A regional synthesis was conducted to compare the direction and consistency of trends across the nine provinces.

Principal component analysis (PCA) was used to examine multivariate similarities and differences among provinces.

The resulting clusters are interpreted as exploratory statistical groupings rather than definitive climatic classifications.

---

# 6. Results

## 6.1. Annual Climatological Characteristics

The annual climatological baseline reveals substantial differences in temperature and precipitation among the nine provinces.

### 6.1.1. Annual Mean Temperature

| Province | Mean T2M (°C) | Minimum–Maximum (°C) | SD (°C) | CV (%) |
|---|---:|---:|---:|---:|
| Adıyaman | 10.78 | 7.97–12.79 | 0.91 | 8.47 |
| Batman | 15.88 | 13.18–17.56 | 0.90 | 5.64 |
| Diyarbakır | 15.23 | 12.44–16.96 | 0.92 | 6.07 |
| Gaziantep | 15.47 | 13.29–17.39 | 0.84 | 5.45 |
| Kilis | 16.98 | 15.00–18.64 | 0.76 | 4.50 |
| Mardin | 15.30 | 12.60–17.02 | 0.89 | 5.79 |
| Siirt | 14.94 | 12.28–16.64 | 0.88 | 5.90 |
| Şanlıurfa | 17.52 | 15.31–19.31 | 0.85 | 4.84 |
| Şırnak | 14.61 | 12.11–16.34 | 0.84 | 5.77 |

Şanlıurfa has the highest reported annual mean temperature (17.52 °C), followed by Kilis (16.98 °C). Şırnak has the lowest reported mean among the eight provinces other than Adıyaman (14.61 °C).

Adıyaman's reported mean temperature of 10.78 °C is markedly lower than the values reported for the other provinces. This difference requires verification against the original NASA POWER coordinates, extracted variables, and aggregation procedures before being interpreted geographically.

Temperature coefficients of variation are retained here as descriptive values from the supplied summary. Because Celsius is an interval scale with an arbitrary zero point, temperature CV values should not be treated as physically robust measures of relative variability.

### 6.1.2. Annual Precipitation

| Province | Mean precipitation (mm) | Minimum–Maximum (mm) | SD (mm) | CV (%) |
|---|---:|---:|---:|---:|
| Adıyaman | 399.7 | 220.2–699.8 | 106.8 | 26.72 |
| Batman | 487.4 | 256.0–762.7 | 107.3 | 22.02 |
| Diyarbakır | 468.1 | 247.3–703.6 | 109.0 | 23.29 |
| Gaziantep | 427.6 | 207.8–741.3 | 125.4 | 29.33 |
| Kilis | 484.8 | 217.0–813.2 | 125.4 | 25.88 |
| Mardin | 389.1 | 182.8–583.0 | 89.5 | 23.01 |
| Siirt | 480.7 | 278.6–761.5 | 113.1 | 23.53 |
| Şanlıurfa | 341.9 | 168.2–754.8 | 121.5 | 35.55 |
| Şırnak | 412.6 | 249.1–632.0 | 95.9 | 23.24 |

Batman has the highest reported mean annual precipitation (487.4 mm), closely followed by Kilis (484.8 mm) and Siirt (480.7 mm).

Şanlıurfa has the lowest mean annual precipitation (341.9 mm) and the highest precipitation coefficient of variation (35.55%). This indicates a comparatively high degree of interannual precipitation variability.

The contrast between Batman and Şanlıurfa is particularly noteworthy. Batman receives approximately 145.5 mm more annual precipitation than Şanlıurfa according to the reported baseline means.

**Main finding:** The annual climatological baseline demonstrates that thermal and precipitation characteristics are not spatially uniform across Southeastern Türkiye.

---

## 6.2. Thermal Season Changes

The MA7-based thermal season analysis reveals substantial differences in the timing and duration of thermal seasons among provinces and comparison periods.

### 6.2.1. Summer Duration

| Province | 1981–1995 (days) | 1996–2010 (days) | 2011–2025 (days) | P3–P1 (days) |
|---|---:|---:|---:|---:|
| Adıyaman | 62.1 | 66.9 | 82.2 | +20.1 |
| Batman | 124.9 | 126.9 | 132.3 | +7.4 |
| Diyarbakır | 122.5 | 124.3 | 126.5 | +4.0 |
| Gaziantep | 121.5 | 121.3 | 125.1 | +3.7 |
| Kilis | 136.0 | 141.5 | 144.9 | +8.9 |
| Mardin | 119.9 | 124.5 | 126.4 | +6.5 |
| Siirt | 117.7 | 117.9 | 125.3 | +7.6 |
| Şanlıurfa | 142.3 | 151.3 | 153.9 | +11.6 |
| Şırnak | 115.8 | 115.5 | 122.4 | +6.6 |

Summer duration increased in all nine provinces between 1981–1995 and 2011–2025.

The largest increase occurred in Adıyaman (+20.1 days), followed by Şanlıurfa (+11.6 days) and Kilis (+8.9 days).

The smallest increase was observed in Gaziantep (+3.7 days), followed by Diyarbakır (+4.0 days).

Şanlıurfa had the longest summer duration in the latest period (153.9 days), whereas Adıyaman had the shortest (82.2 days).

These results indicate that the extension of the warm season is not spatially uniform. The magnitude of the change differs substantially among provinces.

### 6.2.2. Summer Onset

| Province | 1981–1995 (DOY) | 1996–2010 (DOY) | 2011–2025 (DOY) | Sen slope (days/year) |
|---|---:|---:|---:|---:|
| Adıyaman | 182.5 | 176.9 | 171.5 | -0.3828 |
| Batman | 148.9 | 147.3 | 146.1 | -0.1550 |
| Diyarbakır | 150.3 | 148.3 | 148.9 | -0.1144 |
| Gaziantep | 151.3 | 149.6 | 149.7 | -0.1667 |
| Kilis | 142.0 | 139.3 | 136.7 | -0.2759 |
| Mardin | 150.8 | 147.8 | 148.3 | -0.1429 |
| Siirt | 151.6 | 151.4 | 149.7 | -0.1429 |
| Şanlıurfa | 138.6 | 134.3 | 133.8 | -0.1972 |
| Şırnak | 152.3 | 153.0 | 151.0 | -0.1250 |

Negative Sen slopes indicate an earlier estimated summer onset.

Adıyaman shows the strongest negative slope (-0.3828 days/year), followed by Kilis (-0.2759 days/year) and Şanlıurfa (-0.1972 days/year).

The regional mean Sen slope for summer onset is -0.1892 days/year.

### 6.2.3. Summer Cessation

| Province | 1981–1995 (DOY) | 1996–2010 (DOY) | 2011–2025 (DOY) | Sen slope (days/year) |
|---|---:|---:|---:|---:|
| Adıyaman | 243.6 | 242.8 | 252.7 | +0.3652 |
| Batman | 272.8 | 273.3 | 277.5 | +0.1667 |
| Diyarbakır | 271.8 | 271.6 | 274.3 | +0.0952 |
| Gaziantep | 271.7 | 269.9 | 273.9 | +0.0851 |
| Kilis | 277.0 | 279.8 | 280.5 | +0.1790 |
| Mardin | 269.7 | 271.3 | 273.7 | +0.1250 |
| Siirt | 268.3 | 268.3 | 274.0 | +0.2000 |
| Şanlıurfa | 279.9 | 284.5 | 286.7 | +0.3077 |
| Şırnak | 267.1 | 267.5 | 272.4 | +0.1371 |

Positive Sen slopes indicate later summer cessation.

Adıyaman exhibits the largest positive slope (+0.3652 days/year), followed by Şanlıurfa (+0.3077 days/year) and Siirt (+0.2000 days/year).

The regional mean Sen slope is +0.1846 days/year.

### 6.2.4. Winter Duration

| Province | 1981–1995 (days) | 1996–2010 (days) | 2011–2025 (days) | P3–P1 (days) |
|---|---:|---:|---:|---:|
| Adıyaman | 180.1 | 177.8 | 171.9 | -8.2 |
| Batman | 138.7 | 129.6 | 126.9 | -11.8 |
| Diyarbakır | 143.3 | 138.5 | 134.0 | -9.3 |
| Gaziantep | 136.9 | 129.9 | 124.9 | -12.0 |
| Kilis | 117.5 | 107.9 | 97.9 | -19.6 |
| Mardin | 143.1 | 135.5 | 133.5 | -9.6 |
| Siirt | 144.9 | 139.1 | 136.3 | -8.6 |
| Şanlıurfa | 121.5 | 115.5 | 107.1 | -14.4 |
| Şırnak | 151.1 | 142.9 | 142.1 | -9.0 |

Winter duration decreased in all nine provinces.

Kilis recorded the largest reduction (-19.6 days), followed by Şanlıurfa (-14.4 days) and Gaziantep (-12.0 days).

Adıyaman recorded the smallest reduction (-8.2 days).

The regional mean Sen slope for winter duration is -0.3434 days/year, indicating a consistent regional tendency toward shorter winter conditions.

---

## 6.3. Spring and Autumn Transitions

Changes in seasonal transition dates provide additional evidence of the temporal reorganization of thermal conditions.

### 6.3.1. Spring Onset

| Province | Sen slope (days/year) |
|---|---:|
| Adıyaman | -0.0541 |
| Batman | -0.3333 |
| Diyarbakır | -0.1890 |
| Gaziantep | -0.1818 |
| Kilis | -0.5000 |
| Mardin | -0.1905 |
| Siirt | -0.2000 |
| Şanlıurfa | -0.3636 |
| Şırnak | -0.2795 |

All nine provinces exhibit negative spring-onset Sen slopes.

The largest negative slope is observed in Kilis (-0.5000 days/year), followed by Şanlıurfa (-0.3636 days/year) and Batman (-0.3333 days/year).

The regional mean slope is -0.2546 days/year.

### 6.3.2. Autumn Onset

| Province | Sen slope (days/year) |
|---|---:|
| Adıyaman | +0.1213 |
| Batman | +0.1188 |
| Diyarbakır | +0.1667 |
| Gaziantep | +0.1071 |
| Kilis | +0.2000 |
| Mardin | +0.1030 |
| Siirt | +0.1250 |
| Şanlıurfa | +0.1765 |
| Şırnak | +0.2205 |

All nine provinces exhibit positive autumn-onset Sen slopes.

The largest positive slope is observed in Şırnak (+0.2205 days/year), followed by Kilis (+0.2000 days/year) and Şanlıurfa (+0.1765 days/year).

The regional mean slope is +0.1488 days/year.

These results suggest that spring transitions tend to occur earlier, whereas autumn transitions tend to occur later.

---

## 6.4. Threshold Sensitivity Analysis

Thermal season estimates are influenced by the temperature thresholds used to define seasonal transitions.

The following table compares the estimated mean summer duration under three threshold configurations.

| Province | Conservative_Cool | Baseline_Balanced | Warm_Strict | Warm_Strict missing years |
|---|---:|---:|---:|---:|
| Adıyaman | 95.6 | 70.4 | 35.8 | 11 |
| Batman | 149.5 | 128.1 | 102.9 | 0 |
| Diyarbakır | 142.6 | 124.4 | 98.6 | 0 |
| Gaziantep | 146.4 | 122.6 | 88.6 | 0 |
| Kilis | 159.3 | 140.8 | 101.0 | 0 |
| Mardin | 143.8 | 123.6 | 96.3 | 0 |
| Siirt | 139.9 | 120.3 | 94.3 | 0 |
| Şanlıurfa | 162.8 | 149.2 | 115.8 | 0 |
| Şırnak | 135.2 | 117.9 | 89.6 | 0 |

The estimated summer duration decreases under the Warm_Strict configuration in every province.

Şanlıurfa exhibits the longest estimated summer duration under all three configurations.

Adıyaman shows particularly strong sensitivity to threshold selection. Under Warm_Strict, 11 years could not be assigned a valid summer duration. This is an important methodological limitation and should be considered when comparing the province with the other locations.

The standard deviations reported in the original threshold-sensitivity results are:

| Province | Conservative_Cool SD | Baseline_Balanced SD | Warm_Strict SD |
|---|---:|---:|---:|
| Adıyaman | 15.9 | 19.4 | 19.8 |
| Batman | 12.1 | 9.4 | 11.5 |
| Diyarbakır | 12.2 | 10.1 | 11.6 |
| Gaziantep | 13.4 | 12.8 | 14.8 |
| Kilis | 11.7 | 14.5 | 15.7 |
| Mardin | 13.1 | 10.5 | 11.1 |
| Siirt | 12.4 | 10.9 | 11.2 |
| Şanlıurfa | 12.8 | 12.0 | 11.6 |
| Şırnak | 9.8 | 10.0 | 10.8 |

The sensitivity analysis demonstrates that the estimated duration of summer depends strongly on the operational definition of thermal seasons.

---

## 6.5. Regional Seasonal Temperature Trends

The regional synthesis indicates a consistent positive temperature trend in all four seasons.

| Season | Regional mean Sen slope (°C/year) | Positive provinces | MK significant provinces | Pettitt p < 0.10 |
|---|---:|---:|---:|---:|
| DJF | +0.0341 | 9/9 | 5/9 | 6/9 |
| MAM | +0.0410 | 9/9 | 9/9 | 9/9 |
| JJA | +0.0560 | 9/9 | 9/9 | 9/9 |
| SON | +0.0489 | 9/9 | 9/9 | 9/9 |

Summer exhibits the strongest regional warming tendency (+0.0560 °C/year), followed by autumn (+0.0489 °C/year), spring (+0.0410 °C/year), and winter (+0.0341 °C/year).

All nine provinces have positive seasonal temperature slopes in all four seasons.

The winter temperature signal is comparatively less uniform in terms of statistical significance, with five of nine provinces meeting the reported Mann–Kendall significance criterion.

The regional results indicate that warming is not restricted to summer. Instead, it is evident throughout the year, with stronger slopes during the warmer seasons.

---

## 6.6. Regional Seasonal Precipitation Trends

Precipitation trends exhibit a more heterogeneous spatial pattern than temperature trends.

| Season | Regional mean Sen slope (mm/year) | Positive provinces | Negative provinces | MK significant provinces |
|---|---:|---:|---:|---:|
| DJF | +0.8212 | 9/9 | 0/9 | 0/9 |
| MAM | +0.8010 | 8/9 | 1/9 | 1/9 |
| JJA | -0.0183 | 2/9 | 7/9 | 0/9 |
| SON | -0.0971 | 4/9 | 5/9 | 0/9 |

Winter precipitation has a positive regional mean slope, with positive trends in all nine provinces. However, none of these trends reaches the reported 0.05 Mann–Kendall significance level.

Spring precipitation also exhibits a positive regional mean slope. Eight provinces have positive slopes, while one province has a negative slope.

Summer precipitation has a negative regional mean slope, with seven provinces showing negative trends. Autumn precipitation exhibits a spatially mixed pattern.

These results suggest that seasonal precipitation changes are more geographically differentiated than temperature changes.

The findings should therefore be interpreted as evidence of differing seasonal precipitation tendencies rather than proof of a uniform regional increase or decrease.

---

## 6.7. Province-Level Seasonal Temperature and Precipitation Trend Matrix

The following table presents the supplied province-level Sen slopes.

Temperature units are °C/year. Precipitation units are mm/year.

| Province | DJF Temp. | MAM Temp. | JJA Temp. | SON Temp. | DJF Precip. | MAM Precip. | JJA Precip. | SON Precip. |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Adıyaman | +0.0203 | +0.0337 | +0.0637 | +0.0465 | +1.2479 | +0.5021 | -0.0573 | -0.0950 |
| Batman | +0.0410 | +0.0412 | +0.0568 | +0.0493 | +0.4633 | +1.2048 | -0.0800 | +0.0547 |
| Diyarbakır | +0.0346 | +0.0412 | +0.0581 | +0.0513 | +0.2076 | +0.4973 | -0.0765 | -0.2928 |
| Gaziantep | +0.0282 | +0.0426 | +0.0535 | +0.0471 | +0.6026 | +0.2710 | +0.0530 | -0.4590 |
| Kilis | +0.0279 | +0.0467 | +0.0479 | +0.0449 | +1.6501 | -0.0716 | +0.2027 | -0.4431 |
| Mardin | +0.0359 | +0.0434 | +0.0562 | +0.0482 | +0.1444 | +0.3187 | -0.0407 | -0.1219 |
| Siirt | +0.0447 | +0.0411 | +0.0572 | +0.0508 | +1.2455 | +1.7749 | -0.1180 | +0.1029 |
| Şanlıurfa | +0.0312 | +0.0368 | +0.0537 | +0.0499 | +1.1441 | +0.9038 | -0.0052 | +0.1180 |
| Şırnak | +0.0429 | +0.0426 | +0.0570 | +0.0519 | +0.6852 | +1.8084 | -0.0430 | +0.2621 |

### Province-Level Interpretation

**Adıyaman:** The largest reported summer temperature slope in the province matrix is +0.0637 °C/year. Summer duration increased by 20.1 days between P1 and P3. The reported annual mean temperature requires independent data verification.

**Batman:** Seasonal temperature slopes are positive in all four seasons. Summer duration increased by 7.4 days, while winter duration decreased by 11.8 days. Spring precipitation has a positive slope of +1.2048 mm/year.

**Diyarbakır:** Summer temperature increases at +0.0581 °C/year. Summer duration increased by approximately 4.0 days. Autumn precipitation has a negative slope of -0.2928 mm/year.

**Gaziantep:** Seasonal temperature slopes are positive throughout the year. Summer duration increased by 3.7 days, while winter duration decreased by 12.0 days. Autumn precipitation has a negative slope of -0.4590 mm/year.

**Kilis:** Spring temperature has a slope of +0.0467 °C/year. The province exhibits a 19.6-day reduction in winter duration between P1 and P3. Its spring precipitation slope is slightly negative (-0.0716 mm/year).

**Mardin:** Summer temperature increases at +0.0562 °C/year. Summer duration increased by 6.5 days. Seasonal temperature trends are positive in all four seasons.

**Siirt:** The summer temperature slope is +0.0572 °C/year. Spring precipitation has a positive slope of +1.7749 mm/year, while summer precipitation has a negative slope of -0.1180 mm/year.

**Şanlıurfa:** The province has the highest reported annual mean temperature (17.52 °C) and the lowest annual mean precipitation (341.9 mm). Summer duration increased by 11.6 days, and winter duration decreased by 14.4 days.

**Şırnak:** Autumn temperature has a slope of +0.0519 °C/year. Autumn onset has the largest positive slope among the nine provinces (+0.2205 days/year). Spring precipitation has a positive slope of +1.8084 mm/year.

---

## 6.8. Period Comparison: 1981–1995 versus 2011–2025

The period-comparison analysis evaluates the magnitude of changes between the earliest and latest 15-year periods.

### 6.8.1. Summer Duration

| Province | P3–P1 change (days) | ANOVA p-value | η² |
|---|---:|---:|---:|
| Adıyaman | +20.07 | 0.0094 | 0.199 |
| Batman | +7.40 | 0.0794 | 0.114 |
| Diyarbakır | +3.93 | 0.5769 | 0.026 |
| Gaziantep | +3.67 | 0.6587 | 0.020 |
| Kilis | +8.87 | 0.2419 | 0.065 |
| Mardin | +6.47 | 0.2223 | 0.069 |
| Siirt | +7.60 | 0.0913 | 0.108 |
| Şanlıurfa | +11.53 | 0.0180 | 0.174 |
| Şırnak | +6.60 | 0.1014 | 0.103 |

Summer duration increased in every province. The period difference is statistically significant at the reported 0.05 level in Adıyaman and Şanlıurfa.

### 6.8.2. Winter Duration

| Province | P3–P1 change (days) | ANOVA p-value | η² |
|---|---:|---:|---:|
| Adıyaman | -2.33 | 0.3066 | 0.055 |
| Batman | -10.87 | 0.0133 | 0.186 |
| Diyarbakır | -8.47 | 0.0512 | 0.132 |
| Gaziantep | -11.40 | 0.0224 | 0.165 |
| Kilis | -18.93 | 0.0019 | 0.258 |
| Mardin | -9.20 | 0.0123 | 0.189 |
| Siirt | -7.87 | 0.0378 | 0.144 |
| Şanlıurfa | -13.80 | 0.0234 | 0.164 |
| Şırnak | -6.27 | 0.0194 | 0.171 |

Winter duration decreased in all nine provinces. The reported period differences are statistically significant in Batman, Gaziantep, Kilis, Mardin, Siirt, Şanlıurfa, and Şırnak.

Kilis has the largest reduction (-18.93 days) and the largest reported effect size (η² = 0.258).

### 6.8.3. Winter Temperature (DJF)

| Province | P3–P1 change (°C) | ANOVA p-value | η² |
|---|---:|---:|---:|
| Adıyaman | +0.95 | 0.3092 | 0.056 |
| Batman | +1.26 | 0.0755 | 0.118 |
| Diyarbakır | +1.21 | 0.0957 | 0.108 |
| Gaziantep | +0.99 | 0.1075 | 0.103 |
| Kilis | +1.05 | 0.0587 | 0.129 |
| Mardin | +1.30 | 0.0427 | 0.143 |
| Siirt | +1.37 | 0.0359 | 0.150 |
| Şanlıurfa | +1.11 | 0.0668 | 0.124 |
| Şırnak | +1.37 | 0.0130 | 0.191 |

Winter temperature increased in all nine provinces. The reported differences are statistically significant in Mardin, Siirt, and Şırnak.

### 6.8.4. Summer Temperature (JJA)

| Province | P3–P1 change (°C) | ANOVA p-value | η² |
|---|---:|---:|---:|
| Adıyaman | +1.83 | <0.0001 | 0.439 |
| Batman | +1.73 | <0.0001 | 0.478 |
| Diyarbakır | +1.78 | <0.0001 | 0.459 |
| Gaziantep | +1.67 | <0.0001 | 0.399 |
| Kilis | +1.41 | <0.0001 | 0.392 |
| Mardin | +1.75 | <0.0001 | 0.498 |
| Siirt | +1.71 | <0.0001 | 0.505 |
| Şanlıurfa | +1.61 | <0.0001 | 0.396 |
| Şırnak | +1.72 | <0.0001 | 0.550 |

Summer temperature increased in every province, and all reported period comparisons are statistically significant at p < 0.0001.

The largest increase occurred in Adıyaman (+1.83 °C), followed by Diyarbakır (+1.78 °C) and Mardin (+1.75 °C).

The largest reported eta-squared value occurred in Şırnak (η² = 0.550), followed by Siirt (η² = 0.505) and Mardin (η² = 0.498).

This is one of the most consistent findings of the study.

### 6.8.5. Winter Precipitation (DJF)

| Province | P3–P1 change (mm) | ANOVA p-value | η² |
|---|---:|---:|---:|
| Adıyaman | +64.33 | 0.0277 | 0.160 |
| Batman | +20.89 | 0.1045 | 0.104 |
| Diyarbakır | +14.93 | 0.4886 | 0.034 |
| Gaziantep | +37.71 | 0.3469 | 0.050 |
| Kilis | +68.15 | 0.1086 | 0.103 |
| Mardin | +6.87 | 0.7527 | 0.014 |
| Siirt | +33.96 | 0.0420 | 0.143 |
| Şanlıurfa | +66.96 | 0.0418 | 0.143 |
| Şırnak | +20.71 | 0.2132 | 0.073 |

Winter precipitation increased in all nine reported period comparisons. The differences are statistically significant in Adıyaman, Siirt, and Şanlıurfa.

### 6.8.6. Spring Precipitation (MAM)

| Province | P3–P1 change (mm) | ANOVA p-value | η² |
|---|---:|---:|---:|
| Adıyaman | +27.13 | 0.3789 | 0.045 |
| Batman | +47.13 | 0.0936 | 0.107 |
| Diyarbakır | +24.26 | 0.6039 | 0.024 |
| Gaziantep | +32.73 | 0.1969 | 0.074 |
| Kilis | +19.91 | 0.3325 | 0.051 |
| Mardin | +25.53 | 0.2722 | 0.060 |
| Siirt | +64.71 | 0.0030 | 0.241 |
| Şanlıurfa | +52.83 | 0.0145 | 0.183 |
| Şırnak | +61.95 | 0.0022 | 0.252 |

Spring precipitation increased in all nine provinces between P1 and P3. The differences are statistically significant in Siirt, Şanlıurfa, and Şırnak.

Şırnak has the largest reported effect size (η² = 0.252), followed by Siirt (η² = 0.241).

---

## 6.9. Cumulative Precipitation Timing

The regional synthesis includes trends in the dates corresponding to 20%, 50%, and 80% of annual precipitation accumulation.

| Indicator | Regional mean Sen slope (days/year) | Positive provinces | Negative provinces | MK significant provinces |
|---|---:|---:|---:|---:|
| P20 | -0.0826 | 1/9 | 4/9 | 1/9 |
| P50 | -0.0945 | 3/9 | 6/9 | 0/9 |
| P80 | +0.0732 | 6/9 | 3/9 | 0/9 |

The P20 and P50 regional mean slopes are negative, whereas P80 has a positive slope.

However, the province-level directions are not fully consistent, and most trends are not statistically significant.

These findings suggest that changes in rainfall accumulation timing may be spatially heterogeneous. Additional interpretation should be based on the full annual and seasonal precipitation distributions rather than on a single accumulation date.

---

## 6.10. Regional Consensus and Statistical Evidence

The regional consensus analysis summarizes the number of provinces showing positive or negative trends and the number meeting the reported significance criteria.

| Variable | Mean Sen slope | Positive / Negative | MK p < 0.05 | Pettitt p < 0.10 |
|---|---:|---:|---:|---:|
| T2M_JJA | +0.0560 °C/year | 9 / 0 | 9/9 | 9/9 |
| T2M_SON | +0.0489 °C/year | 9 / 0 | 9/9 | 9/9 |
| T2M_MAM | +0.0410 °C/year | 9 / 0 | 9/9 | 9/9 |
| T2M_DJF | +0.0341 °C/year | 9 / 0 | 5/9 | 6/9 |
| PREC_DJF | +0.8212 mm/year | 9 / 0 | 0/9 | 1/9 |
| PREC_MAM | +0.8010 mm/year | 8 / 1 | 1/9 | 3/9 |
| PREC_JJA | -0.0183 mm/year | 2 / 7 | 0/9 | 0/9 |
| PREC_SON | -0.0971 mm/year | 4 / 5 | 0/9 | 0/9 |
| summer_dur | +0.3728 days/year | 9 / 0 | 7/9 | 7/9 |
| winter_dur | -0.3434 days/year | 0 / 9 | 8/9 | 8/9 |
| spring_onset | -0.2546 days/year | 0 / 9 | 9/9 | 4/9 |
| summer_onset | -0.1892 days/year | 0 / 9 | 9/9 | 2/9 |
| summer_end | +0.1846 days/year | 9 / 0 | 2/9 | 4/9 |
| autumn_onset | +0.1488 days/year | 9 / 0 | 4/9 | 2/9 |
| P20 | -0.0826 days/year | 1 / 4 | 1/9 | 1/9 |
| P50 | -0.0945 days/year | 3 / 6 | 0/9 | 0/9 |
| P80 | +0.0732 days/year | 6 / 3 | 0/9 | 0/9 |

The strongest regional consensus is observed in seasonal temperature trends and thermal season duration indicators.

The precipitation timing indicators show weaker and less consistent statistical evidence.

---

## 6.11. Principal Component Analysis and Provincial Clusters

The PCA-based regional synthesis identifies three exploratory clusters.

| Cluster | Provinces |
|---|---|
| Cluster 1 | Adıyaman |
| Cluster 2 | Batman, Diyarbakır, Gaziantep, Mardin, Siirt, Şanlıurfa, Şırnak |
| Cluster 3 | Kilis |

### PCA Coordinates

| Province | Cluster | PC1 | PC2 |
|---|---:|---:|---:|
| Adıyaman | 1 | -2.012 | +5.813 |
| Batman | 2 | -1.417 | -1.004 |
| Diyarbakır | 2 | -0.817 | -1.478 |
| Gaziantep | 2 | +1.870 | -0.106 |
| Kilis | 3 | +5.560 | +0.422 |
| Mardin | 2 | -0.176 | -0.887 |
| Siirt | 2 | -2.667 | -0.959 |
| Şanlıurfa | 2 | +1.155 | +0.571 |
| Şırnak | 2 | -1.495 | -2.373 |

Adıyaman and Kilis form separate single-province clusters, while the remaining seven provinces are grouped together.

These results suggest that Adıyaman and Kilis have distinct multivariate positions in the selected indicator space.

However, the PCA clusters should be interpreted cautiously because the analysis includes only nine provincial units. The explained variance ratios, loading structure, variable standardization, and cluster stability should be considered before treating the groups as robust climatic classifications.

---

# 7. Integrated Provincial Comparison

The following synthesis compares the main characteristics of the nine provinces.

| Province | Annual mean T2M (°C) | Annual precipitation (mm) | Summer duration change (days) | Winter duration change (days) | Summer temperature change (°C) |
|---|---:|---:|---:|---:|---:|
| Adıyaman | 10.78* | 399.7 | +20.07 | -2.33** | +1.83 |
| Batman | 15.88 | 487.4 | +7.40 | -10.87** | +1.73 |
| Diyarbakır | 15.23 | 468.1 | +3.93 | -8.47** | +1.78 |
| Gaziantep | 15.47 | 427.6 | +3.67 | -11.40** | +1.67 |
| Kilis | 16.98 | 484.8 | +8.87 | -18.93** | +1.41 |
| Mardin | 15.30 | 389.1 | +6.47 | -9.20** | +1.75 |
| Siirt | 14.94 | 480.7 | +7.60 | -7.87** | +1.71 |
| Şanlıurfa | 17.52 | 341.9 | +11.53 | -13.80** | +1.61 |
| Şırnak | 14.61 | 412.6 | +6.60 | -6.27** | +1.72 |

\* The reported Adıyaman annual mean temperature requires verification.  
\** Winter-duration values in this table are the P3–P1 values from the period-comparison dataset. The MA7 period summary reports slightly different rounded values for some provinces; the original workbook definitions should be checked before final publication.

### 7.1. Warmest and Coolest Provinces

Şanlıurfa has the highest reported annual mean temperature (17.52 °C), while Adıyaman has the lowest reported value (10.78 °C). The unusually low Adıyaman value requires data-quality verification.

Kilis is the second warmest province (16.98 °C), followed by Batman (15.88 °C).

### 7.2. Wettest and Driest Provinces

Batman has the highest mean annual precipitation (487.4 mm), while Şanlıurfa has the lowest (341.9 mm).

Şanlıurfa also has the highest precipitation CV (35.55%), indicating greater relative interannual variability in annual precipitation.

### 7.3. Strongest Summer Extension

Adıyaman exhibits the largest reported increase in summer duration (+20.07 days), followed by Şanlıurfa (+11.53 days).

Gaziantep exhibits the smallest increase (+3.67 days).

### 7.4. Strongest Winter Reduction

Kilis exhibits the largest winter-duration reduction in the period-comparison dataset (-18.93 days), followed by Şanlıurfa (-13.80 days) and Gaziantep (-11.40 days).

### 7.5. Strongest Summer Warming

Adıyaman has the largest reported summer temperature difference between P1 and P3 (+1.83 °C), followed by Diyarbakır (+1.78 °C) and Mardin (+1.75 °C).

All nine provinces exhibit statistically significant summer temperature differences in the supplied ANOVA results.

---

# 8. Figures and Graphical Results

All figures generated for the analytical stages are presented below. The figures are embedded directly from the repository to support visual examination of the results.

## 8.1. Thermal Season Structure and Seasonal Transitions

### Figure F01. Day-of-Year Envelope and Temperature Thresholds

![F01](F01_DOY_Envelope_Thresholds_EN.png)

### Figure F02. Summer Onset Dates

![F02](F02_Summer_Onset_DOY_EN.png)

### Figure F03. Summer Cessation Dates

![F03](F03_Summer_End_DOY_EN.png)

### Figure F04. Autumn Transition Dates

![F04](F04_Autumn_Transition_DOY_EN.png)

### Figure F05. Summer Duration

![F05](F05_Summer_Duration_EN.png)

### Figure F06. Winter Duration

![F06](F06_Winter_Duration_EN.png)

### Figure F07. Seasonal Transition Durations

![F07](F07_Transition_Durations_EN.png)

### Figure F08. Annual Seasonal Composition

![F08](F08_Annual_Season_Composition_EN.png)

### Figure F09. Summer Duration Sensitivity

![F09](F09_Summer_Length_Sensitivity_EN.png)

### Figure F10. Autumn Transition Sensitivity

![F10](F10_Autumn_Transition_Sensitivity_EN.png)

## 8.2. Climatological Baseline and Precipitation Distribution

### Figure 3.1. Monthly Climatology

![Figure 3.1](Fig3_1_Monthly_Climatology_EN.png)

### Figure 3.2. Seasonal Precipitation Shares

![Figure 3.2](Fig3_2_Seasonal_Precip_Shares_EN.png)

### Figure 3.3. Annual Temperature Anomalies

![Figure 3.3](Fig3_3_Annual_Temp_Anomalies_EN.png)

### Figure 3.4. Annual Precipitation Anomalies

![Figure 3.4](Fig3_4_Annual_Precip_Anomalies_EN.png)

## 8.3. Thermal Season Analysis and Threshold Sensitivity

### Figure 4.1. Spring Onset Dates

![Figure 4.1](Fig4_1_Spring_Onset_DOY_EN.png)

### Figure 4.2. Summer Duration

![Figure 4.2](Fig4_2_Summer_Duration_EN.png)

### Figure 4.3. Thermal Season Transitions

![Figure 4.3](Fig4_3_Thermal_Transitions_EN.png)

### Figure 4.4. MA5 versus MA7 Sensitivity

![Figure 4.4](Fig4_4_MA5_vs_MA7_Sensitivity_EN.png)

### Figure 4b.1. Day-of-Year Envelope and Threshold Sensitivity

![Figure 4b.1](Fig4b_1_DOY_Envelope_Thresholds_EN.png)

### Figure 4b.2. Summer Duration Sensitivity

![Figure 4b.2](Fig4b_2_Summer_Length_Sensitivity_EN.png)

### Figure 4b.3. Summer and Autumn Transition Dates

![Figure 4b.3](Fig4b_3_Summer_Autumn_Dates_EN.png)

### Figure 4b.4. Winter Duration Sensitivity

![Figure 4b.4](Fig4b_4_Winter_Duration_EN.png)

## 8.4. Trend and Change-Point Analysis

### Figure 6.1. Sen's Slope Heatmap of Dates and Durations

![Figure 6.1](Fig6_1_Date_Duration_Sen_Heatmap_EN.png)

### Figure 6.2. Seasonal Temperature Trends

![Figure 6.2](Fig6_2_Seasonal_Temp_Trends_EN.png)

### Figure 6.3. Seasonal Precipitation Trends

![Figure 6.3](Fig6_3_Seasonal_Precip_Trends_EN.png)

### Figure 6.4. Pettitt Change-Point Analysis

![Figure 6.4](Fig6_4_Pettitt_ChangePoints_EN.png)

## 8.5. Academic Period Comparisons

### Figure 7.1. Summer Onset Comparison

![Figure 7.1](Fig7_01_summer_onset_Academic_EN.png)

### Figure 7.2. Summer Cessation Comparison

![Figure 7.2](Fig7_02_summer_end_Academic_EN.png)

### Figure 7.3. Summer Duration Comparison

![Figure 7.3](Fig7_03_summer_dur_Academic_EN.png)

### Figure 7.4. Winter Duration Comparison

![Figure 7.4](Fig7_04_winter_dur_Academic_EN.png)

### Figure 7.5. Spring Onset Comparison

![Figure 7.5](Fig7_05_spring_onset_Academic_EN.png)

### Figure 7.6. Autumn Onset Comparison

![Figure 7.6](Fig7_06_autumn_onset_Academic_EN.png)

### Figure 7.7. Winter Temperature Comparison

![Figure 7.7](Fig7_07_T2M_DJF_Academic_EN.png)

### Figure 7.8. Spring Temperature Comparison

![Figure 7.8](Fig7_08_T2M_MAM_Academic_EN.png)

### Figure 7.9. Summer Temperature Comparison

![Figure 7.9](Fig7_09_T2M_JJA_Academic_EN.png)

### Figure 7.10. Autumn Temperature Comparison

![Figure 7.10](Fig7_10_T2M_SON_Academic_EN.png)

### Figure 7.11. Winter Precipitation Comparison

![Figure 7.11](Fig7_11_PREC_DJF_Academic_EN.png)

### Figure 7.12. Spring Precipitation Comparison

![Figure 7.12](Fig7_12_PREC_MAM_Academic_EN.png)

### Figure 7.13. Summer Precipitation Comparison

![Figure 7.13](Fig7_13_PREC_JJA_Academic_EN.png)

### Figure 7.14. Autumn Precipitation Comparison

![Figure 7.14](Fig7_14_PREC_SON_Academic_EN.png)

### Figure 7.15. P20 Precipitation Accumulation Date

![Figure 7.15](Fig7_15_p20_doy_Academic_EN.png)

### Figure 7.16. P50 Precipitation Accumulation Date

![Figure 7.16](Fig7_16_p50_doy_Academic_EN.png)

### Figure 7.17. P80 Precipitation Accumulation Date

![Figure 7.17](Fig7_17_p80_doy_Academic_EN.png)

### Figure 7.18. Timing Indicators and Effect Sizes

![Figure 7.18](Fig7_18_Shift_EffectSize_Timing_EN.png)

### Figure 7.19. Seasonal Indicators and Effect Sizes

![Figure 7.19](Fig7_19_Shift_EffectSize_Seasonal_EN.png)

## 8.6. Regional Synthesis and Provincial Comparisons

### Figure 8.1. Summer Onset Comparison

![Figure 8.1](Fig8_01_Summer_Onset_Comparison_EN.png)

### Figure 8.2. Summer Duration Trends

![Figure 8.2](Fig8_02_Summer_Duration_Trends_EN.png)

### Figure 8.3. Winter Duration Trends

![Figure 8.3](Fig8_03_Winter_Duration_Trends_EN.png)

### Figure 8.4. Spring and Autumn Transitions

![Figure 8.4](Fig8_04_Spring_Autumn_Transitions_EN.png)

### Figure 8.5. Precipitation Accumulation Dates

![Figure 8.5](Fig8_05_Precip_Accumulation_Dates_EN.png)

### Figure 8.6. Seasonal Temperature Heatmap

![Figure 8.6](Fig8_06_Seasonal_Temp_Heatmap_EN.png)

### Figure 8.7. Seasonal Precipitation Heatmap

![Figure 8.7](Fig8_07_Seasonal_Precip_Heatmap_EN.png)

### Figure 8.8. Regional PCA Clusters

![Figure 8.8](Fig8_08_Regional_PCA_Clusters_EN.png)

### Figure 8.9. Regional Consensus Agreement

![Figure 8.9](Fig8_09_Regional_Consensus_Agreement_EN.png)

---

# 9. Main Scientific Findings

The integrated analysis identifies several important characteristics of climatic transformation across Southeastern Türkiye.

### 9.1. Spatially Consistent Warming

All nine provinces exhibit positive seasonal temperature slopes in winter, spring, summer, and autumn.

Summer has the strongest regional mean Sen slope (+0.0560 °C/year). This indicates that the strongest warming tendency is observed during the warmest season.

### 9.2. Extension of the Warm Season

Summer duration increased in all nine provinces between 1981–1995 and 2011–2025.

The largest increase was observed in Adıyaman (+20.07 days), followed by Şanlıurfa (+11.53 days).

### 9.3. Shortening of Winter Conditions

Winter duration decreased in all nine provinces.

Kilis recorded the largest reduction in the period-comparison dataset (-18.93 days).

The regional mean Sen slope (-0.3434 days/year) further supports the overall negative trend in winter duration.

### 9.4. Changes in Seasonal Transition Timing

Spring onset tends to occur earlier, while autumn onset tends to occur later.

These patterns are consistent with the regional tendencies toward earlier summer onset and later summer cessation.

### 9.5. Strong Summer Temperature Differences

All nine provinces exhibit positive and statistically significant summer temperature differences between the earliest and latest comparison periods.

The reported differences range from +1.41 °C in Kilis to +1.83 °C in Adıyaman.

### 9.6. Heterogeneous Precipitation Responses

Precipitation trends are less consistent than temperature trends.

Winter and spring have positive regional mean slopes, whereas summer and autumn have negative regional mean slopes.

Nevertheless, most province-level precipitation trends do not meet the reported Mann–Kendall significance threshold.

### 9.7. Distinct Provincial Characteristics

The climatological baseline, seasonal indicators, and PCA results demonstrate that the nine provinces do not exhibit identical climatic characteristics.

Şanlıurfa is characterized by the highest reported annual mean temperature and lowest annual mean precipitation. Batman has the highest mean annual precipitation. Kilis exhibits the strongest winter-duration reduction in the period-comparison dataset, while Adıyaman has the largest reported summer-duration extension.

---

# 10. Discussion

The findings indicate that climatic transformation in Southeastern Türkiye is characterized by a strong thermal component and a more heterogeneous precipitation component.

The positive seasonal temperature trends observed in all nine provinces suggest that warming is spatially widespread across the study region. The particularly strong summer and autumn trends indicate that the magnitude of warming differs among seasons.

The extension of summer duration and reduction of winter duration provide an additional temporal dimension to this warming signal. Rather than considering temperature changes only as differences in annual or seasonal averages, the results demonstrate that the estimated timing and duration of thermal conditions have also changed.

The earlier spring and summer onset tendencies, together with later summer cessation and autumn transition tendencies, are consistent with a broader reorganization of the thermal calendar.

The precipitation results require a more cautious interpretation. Positive winter and spring slopes do not establish a uniform increase in precipitation because most province-level trends are not statistically significant. Similarly, negative summer and autumn regional slopes should not be interpreted as definitive evidence of a region-wide decline.

The differences among provinces also demonstrate the importance of spatially explicit climate analysis. Regional averages may conceal important local variations in thermal and precipitation behavior.

The findings therefore support an integrated approach to climate assessment in which seasonal timing, duration, and precipitation distribution are considered alongside conventional temperature and precipitation trends.

---

# 11. Methodological Considerations and Limitations

Several considerations are important when interpreting the results.

### 11.1. NASA POWER Data Characteristics

NASA POWER provides gridded meteorological estimates. These data are not identical to direct station observations. The spatial resolution and underlying data sources should be considered when interpreting provincial differences.

### 11.2. Adıyaman Temperature Verification

The reported annual mean temperature for Adıyaman (10.78 °C) is markedly lower than the values reported for the other eight provinces.

The original coordinates, variable extraction, units, and annual aggregation procedures should be independently checked before this value is used in a final scientific publication.

### 11.3. Temperature Coefficient of Variation

The coefficient of variation is not an ideal relative variability measure for Celsius temperature because Celsius does not have a physically meaningful absolute zero. Temperature standard deviations and anomalies are more appropriate for evaluating variability.

### 11.4. Thermal Threshold Dependence

Thermal season onset and cessation dates depend on the selected thresholds and persistence conditions. The sensitivity results demonstrate that estimated summer duration can vary substantially across alternative configurations.

### 11.5. Temporal Dependence

Climate time series may exhibit serial correlation. Trend significance should therefore be interpreted alongside autocorrelation diagnostics and, where appropriate, modified Mann–Kendall procedures.

### 11.6. Multiple Statistical Tests

The analysis includes multiple provinces, seasons, and indicators. The interpretation of p-values should consider the potential influence of multiple testing. Appropriate correction procedures should be evaluated for inferential claims.

### 11.7. Period Comparisons

The ANOVA results should be interpreted in relation to model assumptions, temporal dependence, variance homogeneity, and the exact observation structure used in the comparison.

### 11.8. PCA Interpretation

The PCA clusters are exploratory because the number of provincial units is limited. Explained variance, component loadings, scaling decisions, and cluster stability should be documented before the clusters are interpreted as robust climatic groupings.

---

# 12. Conclusion

This study investigates changes in climatic seasonality and the temporal redistribution of thermal and precipitation regimes across nine provinces of Southeastern Türkiye during 1981–2025.

The results reveal a coherent regional warming signal. Seasonal temperature trends are positive in all nine provinces, with the strongest regional mean Sen slope occurring in summer (+0.0560 °C/year).

The thermal season analysis indicates that summer duration increased in every province between the earliest and latest comparison periods. The largest reported increase occurred in Adıyaman (+20.07 days), while winter duration decreased in all nine provinces. Kilis recorded the largest winter-duration reduction in the period-comparison dataset (-18.93 days).

The period comparison also demonstrates that summer temperature increased significantly in every province. The reported changes range from +1.41 °C to +1.83 °C between 1981–1995 and 2011–2025.

Precipitation trends are less spatially consistent. Winter and spring exhibit positive regional mean slopes, whereas summer and autumn show predominantly negative tendencies. However, the majority of province-level precipitation trends are not statistically significant.

The combined findings demonstrate that the climatic transformation of Southeastern Türkiye cannot be described solely through changes in annual mean temperature and precipitation. Changes in the timing and duration of thermal seasons provide an additional dimension for understanding regional climate variability and change.

The study contributes to regional climatology by integrating thermal season identification, precipitation timing indicators, non-parametric trend analysis, period comparisons, and multivariate provincial synthesis within a reproducible R-based analytical framework.

---

# 13. Data and Reproducibility

The analysis is based on daily NASA POWER meteorological data for nine provinces during 1981–2025.

The repository includes R scripts, graphical outputs, and Excel-based analytical results.

The principal result files include:

- `Stage3_Climatological_Baseline_1981_2025.xlsx`
- `Stage4_Thermal_Seasons_1981_2025.xlsx`
- `Stage4b_Threshold_Sensitivity_1981_2025.xlsx`
- `Stage4c_All_Thermal_Metrics_1981_2025.xlsx`
- `Stage6_Trend_Analysis_1981_2025.xlsx`
- `Stage7_Period_Comparison_Academic_1981_2025.xlsx`
- `Stage8_Regional_Synthesis_1981_2025.xlsx`

The R scripts used in the analytical workflow are provided in the repository.

**Data source:** NASA POWER  
**Data portal:** https://power.larc.nasa.gov/  
**Software:** R  

---

# 14. Author

**Ahmet Solmaz**

Geography | Climatology | Climate Variability and Change | Environmental Geography | Hydroclimatology

**Education**

- Dicle University — Geography Teaching (2018–2022)
- Harran University — Master's Degree in Geography (2023–2026)

**Research Interests**

- Climate Variability and Climate Change
- Thermal Seasonality
- Temperature Trends and Anomalies
- Precipitation Regimes
- Hydroclimatic Variability
- Climate Extremes
- Environmental Geography
- Statistical Climatology

**Prepared by: Ahmet Solmaz**

---

*This repository presents an R-based academic research project examining climatic seasonality and the temporal redistribution of thermal and precipitation regimes in Southeastern Türkiye. Numerical interpretations are based on the reported analytical outputs and should be considered alongside the methodological and data-quality limitations described above.*
