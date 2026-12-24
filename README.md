# Changing Climatic Seasonality and the Temporal Redistribution of Thermal and Precipitation Regimes in Southeastern Türkiye (1981–2025)

**Author:** Ahmet Solmaz  
**Research Fields:** Climatology | Climate Change | Climate Variability | Hydroclimatology | Environmental Geography  
**Study Period:** 1981–2025  
**Study Region:** Southeastern Türkiye  
**Data Source:** NASA POWER  
**Analysis Environment:** R

---

## Abstract

Climate change affects not only the magnitude of temperature and precipitation but also their seasonal timing, duration, and temporal distribution. Changes in the onset and cessation of thermal seasons may influence agricultural calendars, evaporative demand, water availability, ecosystem functioning, and the frequency of climate-related risks.

This study investigates changes in climatic seasonality and the temporal redistribution of thermal and precipitation regimes across nine provinces in Southeastern Türkiye during 1981–2025. The analysis covers Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Siirt, Şanlıurfa, and Şırnak. Daily climate data obtained from NASA POWER were processed and analysed using R.

The methodological framework combines climatological descriptive statistics, moving-average-based thermal season identification, alternative temperature-threshold scenarios, Mann–Kendall trend analysis, Sen's slope estimator, Pettitt change-point testing, period comparisons, effect-size assessment, and principal component analysis (PCA).

The regional results indicate a coherent warming signal across all four seasons. The strongest regional temperature trend occurs in summer, with a mean Sen's slope of **+0.0560 °C yr⁻¹**. Summer duration increases at a regional mean rate of **+0.3728 days yr⁻¹**, while winter duration decreases by **−0.3434 days yr⁻¹**. The period comparison also indicates substantial summer warming across all nine provinces, with summer temperature differences ranging from **+1.41 °C to +1.83 °C** between the first and third analysis periods.

Precipitation changes are more seasonally and spatially heterogeneous. Regional mean trends suggest increasing winter and spring precipitation, whereas summer and autumn precipitation show weak negative tendencies. PCA further identifies Adıyaman and Kilis as separate climatic clusters, while the remaining seven provinces form a larger regional group.

Overall, the findings suggest that climatic change in Southeastern Türkiye is expressed not only through warming but also through the redistribution of thermal seasons and seasonal precipitation characteristics.

**Keywords:** Climatic seasonality; thermal seasons; seasonal temperature trends; precipitation variability; Mann–Kendall; Sen's slope; Pettitt test; principal component analysis; NASA POWER; Southeastern Türkiye.

---

## 1. Introduction

Climate change is commonly evaluated through long-term variations in temperature and precipitation. However, changes in the timing and duration of climatic seasons provide an additional dimension for understanding regional climate transformation.

A region may experience an increase in mean temperature while simultaneously undergoing earlier summer onset, later summer termination, shorter winter conditions, and changes in the seasonal concentration of precipitation. These processes can substantially modify the temporal structure of the regional climate system.

Southeastern Türkiye is particularly important for such an investigation because of its continental climatic characteristics, strong seasonal temperature contrasts, spatial differences in precipitation, and sensitivity to regional hydroclimatic variability.

The present study therefore examines the temporal redistribution of thermal and precipitation regimes rather than limiting the assessment to conventional annual climate averages.

### 1.1. Research Objectives

The principal objectives are:

1. To characterize the annual temperature and precipitation regimes of nine provinces during 1981–2025.
2. To identify changes in the onset and termination of thermal seasons.
3. To quantify changes in summer and winter duration.
4. To evaluate the sensitivity of thermal-season estimates to alternative moving-average and temperature-threshold approaches.
5. To identify seasonal temperature and precipitation trends using Mann–Kendall and Sen's slope methods.
6. To investigate possible temporal discontinuities using the Pettitt test.
7. To compare climatic conditions across three consecutive analysis periods.
8. To quantify the magnitude of inter-period differences using effect-size statistics.
9. To identify similarities and differences among the nine provinces through PCA.
10. To develop an integrated regional assessment of climatic seasonality and temporal redistribution.

### 1.2. Research Questions

The study addresses the following questions:

- Has summer begun earlier in Southeastern Türkiye?
- Has the duration of summer increased during 1981–2025?
- Has winter duration decreased?
- Are seasonal temperature increases spatially consistent across the nine provinces?
- Is precipitation undergoing a comparable seasonal redistribution?
- Are the observed results robust to alternative thermal-season definitions?
- Which provinces exhibit similar climatic characteristics?
- Are changes in seasonal timing accompanied by changes in seasonal temperature and precipitation regimes?

---

## 2. Study Area

The study covers nine provinces in Southeastern Türkiye:

| Province | General climatic context |
|---|---|
| Adıyaman | Transitional climatic characteristics and comparatively distinct thermal statistics |
| Batman | Warm continental conditions |
| Diyarbakır | Strong seasonal thermal contrasts |
| Gaziantep | Transitional characteristics between continental and Mediterranean influences |
| Kilis | Relatively warm thermal conditions |
| Mardin | Elevated and transitional regional climatic characteristics |
| Siirt | Distinct seasonal precipitation and temperature variability |
| Şanlıurfa | Strongly warm and relatively dry conditions |
| Şırnak | Local climatic differentiation associated with regional topography |

The inclusion of all nine provinces enables the identification of both regional-scale climatic tendencies and province-specific responses.

---

## 3. Data and Variables

Daily climate data were obtained from the NASA Prediction of Worldwide Energy Resources (NASA POWER) database and processed using R.

The analysis uses the following variables:

| Variable | Description | Unit |
|---|---|---|
| T2M | Mean air temperature at 2 m | °C |
| T2M_MAX | Maximum air temperature at 2 m | °C |
| T2M_MIN | Minimum air temperature at 2 m | °C |
| PRECTOTCORR | Corrected total precipitation | mm |

The study period is 1981–2025.

The daily observations were organized to calculate annual, monthly, and seasonal climate indicators. Thermal-season dates were expressed as day of year (DOY), while precipitation accumulation dates were evaluated through cumulative annual precipitation percentages.

### 3.1. Data Processing

The analytical workflow includes:

- Data retrieval and organization.
- Temporal consistency checks.
- Daily-to-monthly and daily-to-annual aggregation.
- Seasonal classification.
- Moving-average calculation.
- Thermal-season identification.
- Annual precipitation accumulation calculations.
- Province-level statistical summaries.

The results presented in this repository are based on the processed datasets and Excel output files provided in the project.

---

## 4. Methodology

### 4.1. Descriptive Climatological Statistics

Annual temperature and precipitation statistics were calculated for each province.

The principal indicators include:

- Arithmetic mean.
- Minimum and maximum values.
- Standard deviation.
- Coefficient of variation.

The coefficient of variation was used to compare relative variability between provinces.

\[
CV = \frac{SD}{\bar{x}}\times 100
\]

where \(SD\) represents standard deviation and \(\bar{x}\) represents the arithmetic mean.

### 4.2. Thermal-Season Identification

Thermal seasons were evaluated using moving-average temperature series.

The analysis considered the timing of spring, summer, autumn, and winter transitions. Seasonal dates were expressed as day of year.

The principal indicators include:

- Spring onset.
- Summer onset.
- Summer termination.
- Autumn onset.
- Winter onset.
- Summer duration.
- Winter duration.
- Number of cold days below 10 °C.

The main thermal-season results were calculated using the MA7 approach.

### 4.3. Moving-Average Sensitivity

The MA5 and MA7 approaches were compared to determine whether the estimated seasonal transition dates were sensitive to the smoothing procedure.

The reported differences were:

| Indicator | Observed difference range |
|---|---:|
| Spring onset | −1.73 to −0.40 days |
| Summer onset | −0.53 to +0.29 days |
| Summer duration | −0.33 to +1.07 days |
| Winter onset | −0.69 to +0.71 days |

The relatively small differences indicate that the principal seasonal timing estimates are not strongly dependent on the choice between MA5 and MA7.

### 4.4. Temperature-Threshold Sensitivity

Three alternative thermal-season scenarios were evaluated:

- Conservative_Cool
- Baseline_Balanced
- Warm_Strict

The purpose was to determine how alternative thermal thresholds influence the estimated duration of summer.

### 4.5. Mann–Kendall Trend Test

The Mann–Kendall test was used to assess the presence and direction of monotonic temporal trends.

The significance level was evaluated using the conventional threshold of \(p < 0.05\).

### 4.6. Sen's Slope Estimator

Sen's slope was used to quantify the magnitude of temporal trends.

For temperature variables, the slope is expressed in °C yr⁻¹. For seasonal timing and duration variables, it is expressed in days yr⁻¹. For precipitation variables, it is expressed in mm yr⁻¹.

Positive values indicate increasing tendencies, whereas negative values indicate decreasing tendencies.

### 4.7. Pettitt Change-Point Test

The Pettitt test was used to investigate potential temporal discontinuities in the climate series.

The regional synthesis reports the number of provinces with Pettitt test results below \(p < 0.10\).

### 4.8. Period Comparison

The study period was divided into three intervals:

- P1: 1981–1995
- P2: 1996–2010
- P3: 2011–2025

The difference between P3 and P1 was calculated to assess long-term changes between the first and final analysis periods.

ANOVA p-values and eta-squared (\(\eta^2\)) were used to evaluate statistical differences and effect magnitude.

### 4.9. Principal Component Analysis

PCA was applied to identify similarities and differences among the nine provinces based on their climatic characteristics.

The resulting provincial clusters were used to evaluate the spatial structure of regional climatic variability.

---

# 5. Results

## 5.1. Annual Climatological Characteristics

The annual climatological baseline reveals substantial differences in temperature and precipitation among the nine provinces.

### Table 1. Annual temperature and precipitation statistics (1981–2025)

| Province | Mean T2M (°C) | T2M Min–Max (°C) | T2M SD | T2M CV (%) | Mean precipitation (mm) | Precipitation Min–Max (mm) | Precipitation SD | Precipitation CV (%) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Adıyaman | 10.78 | 7.97–12.79 | 0.91 | 8.47 | 399.7 | 220.2–699.8 | 106.8 | 26.72 |
| Batman | 15.88 | 13.18–17.56 | 0.90 | 5.64 | 487.4 | 256.0–762.7 | 107.3 | 22.02 |
| Diyarbakır | 15.23 | 12.44–16.96 | 0.92 | 6.07 | 468.1 | 247.3–703.6 | 109.0 | 23.29 |
| Gaziantep | 15.47 | 13.29–17.39 | 0.84 | 5.45 | 427.6 | 207.8–741.3 | 125.4 | 29.33 |
| Kilis | 16.98 | 15.00–18.64 | 0.76 | 4.50 | 484.8 | 217.0–813.2 | 125.4 | 25.88 |
| Mardin | 15.30 | 12.60–17.02 | 0.89 | 5.79 | 389.1 | 182.8–583.0 | 89.5 | 23.01 |
| Siirt | 14.94 | 12.28–16.64 | 0.88 | 5.90 | 480.7 | 278.6–761.5 | 113.1 | 23.53 |
| Şanlıurfa | 17.52 | 15.31–19.31 | 0.85 | 4.84 | 341.9 | 168.2–754.8 | 121.5 | 35.55 |
| Şırnak | 14.61 | 12.11–16.34 | 0.84 | 5.77 | 412.6 | 249.1–632.0 | 95.9 | 23.24 |

### 5.1.1. Province-Level Interpretation

**Adıyaman:** The reported annual mean temperature is 10.78 °C, distinctly lower than the values reported for the other eight provinces. Its mean annual precipitation is 399.7 mm, with a precipitation coefficient of variation of 26.72%. The temperature value is sufficiently distinct to warrant a specific data-quality and spatial-representativeness check before regional interpretation.

**Batman:** Batman has a mean temperature of 15.88 °C and the highest annual precipitation mean among the nine provinces, at 487.4 mm. Its precipitation CV of 22.02% is the lowest in the dataset, indicating comparatively lower relative interannual variability.

**Diyarbakır:** The mean temperature is 15.23 °C and mean precipitation is 468.1 mm. Its precipitation CV is 23.29%, indicating moderate relative variability.

**Gaziantep:** Gaziantep has a mean temperature of 15.47 °C and mean precipitation of 427.6 mm. Its precipitation CV of 29.33% indicates substantial relative variability.

**Kilis:** Kilis has a mean temperature of 16.98 °C, the second-highest value after Şanlıurfa. Its mean precipitation is 484.8 mm, and its annual temperature standard deviation is 0.76 °C.

**Mardin:** Mardin has a mean temperature of 15.30 °C and mean precipitation of 389.1 mm. Its precipitation standard deviation of 89.5 mm is the lowest among the nine provinces.

**Siirt:** Siirt has a mean temperature of 14.94 °C and mean precipitation of 480.7 mm. Its precipitation range is 278.6–761.5 mm, indicating considerable variation between relatively dry and wet years.

**Şanlıurfa:** Şanlıurfa has the highest mean temperature, at 17.52 °C, and the lowest mean annual precipitation, at 341.9 mm. Its precipitation CV of 35.55% is the highest among the provinces, indicating particularly high relative precipitation variability.

**Şırnak:** The mean temperature is 14.61 °C and mean precipitation is 412.6 mm. Its precipitation CV is 23.24%, while the annual precipitation standard deviation is 95.9 mm.

### 5.1.2. Regional Comparison

Three important patterns emerge:

1. Şanlıurfa and Kilis exhibit the highest annual mean temperatures.
2. Batman, Kilis, and Siirt have relatively high annual precipitation means.
3. Şanlıurfa combines the lowest annual precipitation mean with the highest precipitation CV.

These results indicate that regional warming and precipitation variability do not follow an identical spatial pattern.

**Figure 1. Monthly climatological characteristics**

![Monthly climatology](Fig3_1_Monthly_Climatology_EN.png)

The monthly climatology figure provides the seasonal background for interpreting the annual statistics. It allows the comparison of the annual thermal cycle and monthly precipitation distribution across the study region.

**Figure 2. Seasonal precipitation shares**

![Seasonal precipitation shares](Fig3_2_Seasonal_Precip_Shares_EN.png)

The seasonal precipitation shares illustrate how annual precipitation is distributed among the four seasons. This is important because similar annual precipitation totals can correspond to substantially different seasonal water-availability regimes.

**Figure 3. Annual temperature anomalies**

![Annual temperature anomalies](Fig3_3_Annual_Temp_Anomalies_EN.png)

Annual temperature anomalies provide a temporal perspective on regional thermal variability. The figure should be interpreted together with the seasonal trend results, which indicate that warming is not restricted to a single season.

**Figure 4. Annual precipitation anomalies**

![Annual precipitation anomalies](Fig3_4_Annual_Precip_Anomalies_EN.png)

Annual precipitation anomalies demonstrate the variability of wet and dry years. The results are consistent with the broader finding that precipitation changes are less spatially coherent than temperature changes.

---

## 5.2. Changes in Thermal-Season Timing

The MA7-based thermal-season analysis reveals important changes in the timing and duration of seasonal conditions.

### Table 2. Thermal-season characteristics by province and analysis period

All dates are expressed as day of year (DOY). Summer duration and cold-day indicators are expressed in days.

| Province | Period | Spring onset | Summer onset | Summer end | Summer duration | Autumn onset | Winter onset | Cold days below 10 °C |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Adıyaman | 1981–1995 | 109.0 | 182.5 | 243.6 | 62.1 | 278.9 | 298.3 | 180.1 |
| Adıyaman | 1996–2010 | 108.5 | 176.9 | 242.8 | 66.9 | 281.1 | 300.1 | 177.8 |
| Adıyaman | 2011–2025 | 108.7 | 171.5 | 252.7 | 82.2 | 281.9 | 301.1 | 171.9 |
| Batman | 1981–1995 | 87.6 | 148.9 | 272.8 | 124.9 | 299.7 | 313.9 | 138.7 |
| Batman | 1996–2010 | 84.7 | 147.3 | 273.3 | 126.9 | 300.1 | 322.6 | 129.6 |
| Batman | 2011–2025 | 77.3 | 146.1 | 277.5 | 132.3 | 301.9 | 321.9 | 126.9 |
| Diyarbakır | 1981–1995 | 89.3 | 150.3 | 271.8 | 122.5 | 296.2 | 312.1 | 143.3 |
| Diyarbakır | 1996–2010 | 89.5 | 148.3 | 271.6 | 124.3 | 298.3 | 317.6 | 138.5 |
| Diyarbakır | 2011–2025 | 84.5 | 148.9 | 274.3 | 126.5 | 299.3 | 318.4 | 134.0 |
| Gaziantep | 1981–1995 | 85.3 | 151.3 | 271.7 | 121.5 | 299.1 | 314.9 | 136.9 |
| Gaziantep | 1996–2010 | 83.9 | 149.6 | 269.9 | 121.3 | 300.1 | 322.0 | 129.9 |
| Gaziantep | 2011–2025 | 77.1 | 149.7 | 273.9 | 125.1 | 300.5 | 322.5 | 124.9 |
| Kilis | 1981–1995 | 75.4 | 142.0 | 277.0 | 136.0 | 305.5 | 322.5 | 117.5 |
| Kilis | 1996–2010 | 67.3 | 139.3 | 279.8 | 141.5 | 305.5 | 330.9 | 107.9 |
| Kilis | 2011–2025 | 61.1 | 136.7 | 280.5 | 144.9 | 310.5 | 332.5 | 97.9 |
| Mardin | 1981–1995 | 89.7 | 150.8 | 269.7 | 119.9 | 298.7 | 313.1 | 143.1 |
| Mardin | 1996–2010 | 88.5 | 147.8 | 271.3 | 124.5 | 298.7 | 320.3 | 135.5 |
| Mardin | 2011–2025 | 85.0 | 148.3 | 273.7 | 126.4 | 300.7 | 319.3 | 133.5 |
| Siirt | 1981–1995 | 91.3 | 151.6 | 268.3 | 117.7 | 294.9 | 311.7 | 144.9 |
| Siirt | 1996–2010 | 88.6 | 151.4 | 268.3 | 117.9 | 297.8 | 317.7 | 139.1 |
| Siirt | 2011–2025 | 85.9 | 149.7 | 274.0 | 125.3 | 297.7 | 317.7 | 136.3 |
| Şanlıurfa | 1981–1995 | 76.3 | 138.6 | 279.9 | 142.3 | 304.7 | 318.4 | 121.5 |
| Şanlıurfa | 1996–2010 | 72.6 | 134.3 | 284.5 | 151.3 | 304.9 | 327.8 | 115.5 |
| Şanlıurfa | 2011–2025 | 66.7 | 133.8 | 286.7 | 153.9 | 309.4 | 329.3 | 107.1 |
| Şırnak | 1981–1995 | 96.7 | 152.3 | 267.1 | 115.8 | 292.9 | 310.4 | 151.1 |
| Şırnak | 1996–2010 | 94.3 | 153.0 | 267.5 | 115.5 | 297.1 | 317.3 | 142.9 |
| Şırnak | 2011–2025 | 88.5 | 151.0 | 272.4 | 122.4 | 297.0 | 316.5 | 142.1 |

### 5.2.1. Province-Level Interpretation

**Adıyaman:** Summer onset shifts from DOY 182.5 to 171.5 between P1 and P3. Summer duration increases from 62.1 to 82.2 days, representing a 20.1-day increase. The province displays a particularly pronounced increase in estimated summer duration.

**Batman:** Summer onset shifts from DOY 148.9 to 146.1, while summer termination shifts from DOY 272.8 to 277.5. Summer duration increases from 124.9 to 132.3 days. The number of cold days decreases from 138.7 to 126.9.

**Diyarbakır:** Summer duration increases from 122.5 to 126.5 days. Summer termination shifts from DOY 271.8 to 274.3. The cold-day indicator decreases from 143.3 to 134.0 days.

**Gaziantep:** Summer duration increases from 121.5 to 125.1 days. Summer termination shifts from DOY 271.7 to 273.9, while the cold-day indicator decreases from 136.9 to 124.9 days.

**Kilis:** Summer onset shifts from DOY 142.0 to 136.7, while summer termination shifts from DOY 277.0 to 280.5. Summer duration increases from 136.0 to 144.9 days. Cold days decrease from 117.5 to 97.9.

**Mardin:** Summer duration increases from 119.9 to 126.4 days. Summer termination shifts from DOY 269.7 to 273.7, indicating a later termination of the identified summer period.

**Siirt:** Summer duration increases from 117.7 to 125.3 days. Summer termination shifts from DOY 268.3 to 274.0. The cold-day indicator decreases from 144.9 to 136.3 days.

**Şanlıurfa:** Summer duration increases from 142.3 to 153.9 days, the longest summer duration in the P3 period. Summer onset shifts from DOY 138.6 to 133.8, while summer termination shifts from DOY 279.9 to 286.7.

**Şırnak:** Summer duration increases from 115.8 to 122.4 days. Summer termination shifts from DOY 267.1 to 272.4. The cold-day indicator decreases from 151.1 to 142.1 days.

### 5.2.2. Regional Comparison of Thermal Seasons

The comparison between P1 and P3 indicates that summer duration increases in all nine provinces.

The largest increase occurs in Adıyaman (+20.1 days), followed by Şanlıurfa (+11.6 days) and Kilis (+8.9 days).

The smallest increase occurs in Gaziantep (+3.6 days) and Diyarbakır (+4.0 days).

These results demonstrate that the expansion of the thermally defined summer period is widespread, although its magnitude differs considerably between provinces.

**Figure 5. Day-of-year envelope and thermal thresholds**

![DOY envelope and thresholds](F01_DOY_Envelope_Thresholds_EN.png)

This figure illustrates the temporal distribution of thermal-season transitions and the threshold framework used to identify them. It provides the methodological basis for interpreting changes in seasonal boundaries.

**Figure 6. Summer onset**

![Summer onset](F02_Summer_Onset_DOY_EN.png)

The summer-onset figure visualizes changes in the timing of the beginning of the thermally defined summer period. Earlier onset is particularly evident in the period comparison for provinces such as Şanlıurfa, Kilis, and Adıyaman.

**Figure 7. Summer termination**

![Summer termination](F03_Summer_End_DOY_EN.png)

The figure demonstrates the temporal behaviour of summer termination. The later summer termination observed in most provinces contributes to the overall increase in summer duration.

**Figure 8. Autumn transition**

![Autumn transition](F04_Autumn_Transition_DOY_EN.png)

The autumn-transition figure provides complementary evidence of changes in the transition from warm-season to cooler-season conditions. Its interpretation should be considered alongside summer termination and winter onset rather than as an independent measure of warming.

**Figure 9. Summer duration**

![Summer duration](F05_Summer_Duration_EN.png)

The figure highlights the expansion of the thermally defined summer period. The increase in all nine provinces between P1 and P3 supports the conclusion that summer duration has become longer across the study region.

**Figure 10. Winter duration**

![Winter duration](F06_Winter_Duration_EN.png)

The winter-duration figure illustrates changes in the length of the thermally defined winter period. The regional Sen's slope indicates a decreasing tendency, although the magnitude and statistical significance vary between provinces.

**Figure 11. Seasonal transition durations**

![Transition durations](F07_Transition_Durations_EN.png)

The figure provides a comparative assessment of the duration and timing of seasonal transitions. It is useful for examining whether seasonal changes are concentrated in summer or extend to the broader annual thermal cycle.

**Figure 12. Annual seasonal composition**

![Annual seasonal composition](F08_Annual_Season_Composition_EN.png)

This figure summarizes the relative temporal structure of the four seasons. The observed expansion of summer and contraction of winter suggest a redistribution of the annual thermal calendar.

**Figure 13. Summer-length sensitivity**

![Summer-length sensitivity](F09_Summer_Length_Sensitivity_EN.png)

The figure evaluates the sensitivity of estimated summer duration to alternative analytical settings. It is important for distinguishing robust climatic signals from results that may depend on methodological choices.

**Figure 14. Autumn-transition sensitivity**

![Autumn-transition sensitivity](F10_Autumn_Transition_Sensitivity_EN.png)

The figure evaluates the sensitivity of autumn-transition estimates. The comparison provides an additional robustness assessment for seasonal-boundary identification.

---

## 5.3. Sensitivity of Thermal-Season Estimates

### Table 3. Summer-duration sensitivity under alternative threshold scenarios

Values represent mean summer duration and its standard deviation.

| Province | Conservative_Cool | Baseline_Balanced | Warm_Strict | Warm_Strict NA years |
|---|---:|---:|---:|---:|
| Adıyaman | 95.6 (15.9) | 70.4 (19.4) | 35.8 (19.8) | 11 |
| Batman | 149.5 (12.1) | 128.1 (9.4) | 102.9 (11.5) | 0 |
| Diyarbakır | 142.6 (12.2) | 124.4 (10.1) | 98.6 (11.6) | 0 |
| Gaziantep | 146.4 (13.4) | 122.6 (12.8) | 88.6 (14.8) | 0 |
| Kilis | 159.3 (11.7) | 140.8 (14.5) | 101.0 (15.7) | 0 |
| Mardin | 143.8 (13.1) | 123.6 (10.5) | 96.3 (11.1) | 0 |
| Siirt | 139.9 (12.4) | 120.3 (10.9) | 94.3 (11.2) | 0 |
| Şanlıurfa | 162.8 (12.8) | 149.2 (12.0) | 115.8 (11.6) | 0 |
| Şırnak | 135.2 (9.8) | 117.9 (10.0) | 89.6 (10.8) | 0 |

### 5.3.1. Interpretation

The results demonstrate that estimated summer duration is sensitive to the selected thermal threshold.

Şanlıurfa has the longest summer duration under all three scenarios, with values of 162.8, 149.2, and 115.8 days, respectively.

Kilis also exhibits relatively long summer periods, with 159.3 days under Conservative_Cool and 140.8 days under Baseline_Balanced.

Adıyaman presents a particularly important methodological result. Under the Warm_Strict scenario, 11 years have missing summer-duration estimates. This indicates that the strict threshold is not consistently reached according to the operational definition in those years.

Therefore, the Baseline_Balanced scenario provides a useful central reference for the main comparisons, while the alternative scenarios demonstrate the uncertainty associated with thermal-season definitions.

**Figure 15. Spring onset**

![Spring onset](Fig4_1_Spring_Onset_DOY_EN.png)

The figure illustrates changes in the timing of spring onset. The regional Sen's slope indicates an earlier spring-onset tendency, although province-level magnitudes differ.

**Figure 16. Summer duration by period**

![Summer duration](Fig4_2_Summer_Duration_EN.png)

This figure presents the temporal evolution of summer duration and complements the period-based results in Table 2.

**Figure 17. Thermal transitions**

![Thermal transitions](Fig4_3_Thermal_Transitions_EN.png)

The figure provides an integrated view of the timing of thermal transitions and helps identify the relationship between earlier warm-season onset and later summer termination.

**Figure 18. MA5 versus MA7 sensitivity**

![MA5 versus MA7 sensitivity](Fig4_4_MA5_vs_MA7_Sensitivity_EN.png)

The relatively small differences between the two moving-average approaches indicate that the main thermal-season estimates are reasonably stable with respect to the smoothing window.

**Figure 19. Threshold-based DOY envelope**

![Threshold DOY envelope](Fig4b_1_DOY_Envelope_Thresholds_EN.png)

The figure illustrates how alternative threshold definitions influence the identification of thermal-season boundaries.

**Figure 20. Summer-length sensitivity**

![Summer-length sensitivity](Fig4b_2_Summer_Length_Sensitivity_EN.png)

The figure demonstrates the differences in estimated summer length under the three alternative scenarios. It highlights the importance of reporting threshold sensitivity in thermal-season research.

**Figure 21. Summer and autumn dates**

![Summer and autumn dates](Fig4b_3_Summer_Autumn_Dates_EN.png)

The figure provides a joint comparison of summer and autumn timing. The relationship between later summer termination and autumn transition is important for interpreting seasonal redistribution.

**Figure 22. Winter-duration sensitivity**

![Winter-duration sensitivity](Fig4b_4_Winter_Duration_EN.png)

The figure illustrates the sensitivity of winter-duration estimates to the selected thermal definition and complements the regional finding of decreasing winter duration.

---

## 5.4. Seasonal Temperature and Precipitation Trends

The regional trend synthesis indicates that temperature increases are consistent across the four seasons.

### Table 4. Regional consensus of seasonal trends and climatic indicators

| Variable | Mean Sen's slope | SD of Sen's slopes | Positive / Negative provinces | Significant MK results (p < 0.05) | Pettitt results (p < 0.10) | Regional interpretation |
|---|---:|---:|---:|---:|---:|---|
| T2M_JJA | +0.0560 °C yr⁻¹ | 0.0042 | 9 / 0 | 9 / 9 | 9 / 9 | Consistent increase |
| T2M_SON | +0.0489 °C yr⁻¹ | 0.0024 | 9 / 0 | 9 / 9 | 9 / 9 | Consistent increase |
| T2M_MAM | +0.0410 °C yr⁻¹ | 0.0038 | 9 / 0 | 9 / 9 | 9 / 9 | Consistent increase |
| T2M_DJF | +0.0341 °C yr⁻¹ | 0.0080 | 9 / 0 | 5 / 9 | 6 / 9 | Consistent increase |
| PREC_DJF | +0.8212 mm yr⁻¹ | 0.5223 | 9 / 0 | 3 / 9 | 1 / 9 | Increasing tendency |
| PREC_MAM | +0.8010 mm yr⁻¹ | 0.6702 | 8 / 1 | 2 / 9 | 3 / 9 | Predominantly increasing |
| PREC_JJA | −0.0183 mm yr⁻¹ | 0.0961 | 2 / 7 | 0 / 9 | 0 / 9 | Weak decreasing tendency |
| PREC_SON | −0.0971 mm yr⁻¹ | 0.2569 | 4 / 5 | 0 / 9 | 0 / 9 | Spatially mixed |

*The province counts above reproduce the regional synthesis output supplied for this study. They should be interpreted as counts of province-level test outcomes, not as independent regional significance tests.*

### 5.4.1. Seasonal Temperature Trends

**Summer (JJA):** The highest regional mean Sen's slope is observed in summer (+0.0560 °C yr⁻¹). All nine provinces show positive slopes, and the regional synthesis reports significant Mann–Kendall results in all nine provinces.

**Autumn (SON):** The regional mean trend is +0.0489 °C yr⁻¹. All nine provinces show positive trends, indicating that warming extends beyond the summer season.

**Spring (MAM):** The regional mean Sen's slope is +0.0410 °C yr⁻¹. The nine provinces display positive trends, supporting the regional consistency of spring warming.

**Winter (DJF):** The regional mean trend is +0.0341 °C yr⁻¹. Although all nine provincial slopes are positive, the number of significant Mann–Kendall results is lower than in the other seasons.

The seasonal ordering of regional warming is therefore:

**Summer > Autumn > Spring > Winter.**

### 5.4.2. Seasonal Precipitation Trends

**Winter precipitation:** The regional mean Sen's slope is +0.8212 mm yr⁻¹. All nine provincial slopes are positive, although only three provinces are reported as statistically significant in the Mann–Kendall assessment.

**Spring precipitation:** The regional mean slope is +0.8010 mm yr⁻¹. Eight provinces show positive trends and one province shows a negative trend.

**Summer precipitation:** The regional mean slope is −0.0183 mm yr⁻¹. Seven provinces show negative slopes, but none of the nine provincial trends is reported as statistically significant.

**Autumn precipitation:** The regional mean slope is −0.0971 mm yr⁻¹. The provincial directions are mixed, with four positive and five negative slopes.

These results indicate that precipitation changes are more spatially heterogeneous and statistically less consistent than temperature changes.

**Figure 23. Sen's slopes of seasonal timing and duration**

![Sen slope heatmap](Fig6_1_Date_Duration_Sen_Heatmap_EN.png)

The heatmap provides a comparative representation of temporal changes in seasonal dates and durations. It is particularly useful for identifying the regional tendency toward earlier summer onset, later summer termination, and longer summer duration.

**Figure 24. Seasonal temperature trends**

![Seasonal temperature trends](Fig6_2_Seasonal_Temp_Trends_EN.png)

The figure demonstrates the consistency of positive seasonal temperature trends. The strongest regional warming signal occurs during summer, followed by autumn, spring, and winter.

**Figure 25. Seasonal precipitation trends**

![Seasonal precipitation trends](Fig6_3_Seasonal_Precip_Trends_EN.png)

The figure illustrates the seasonal and spatial heterogeneity of precipitation trends. Increasing tendencies dominate winter and spring, while summer and autumn show weaker or mixed tendencies.

**Figure 26. Pettitt change-point results**

![Pettitt change points](Fig6_4_Pettitt_ChangePoints_EN.png)

The figure presents potential change points identified by the Pettitt test. These results indicate that some climate series may contain temporal discontinuities, although a statistical change point should not automatically be interpreted as evidence of a single external climatic cause.

---

## 5.5. Province-Level Sen's Slope Results

The following table presents the province-level Sen's slopes for thermal-season timing, seasonal temperature, and seasonal precipitation.

### Table 5. Province-level Sen's slope matrix

| Province | Spring onset | Summer onset | Summer end | Autumn onset | Summer duration | Winter duration | DJF temp. | MAM temp. | JJA temp. | SON temp. | DJF precip. | MAM precip. | JJA precip. | SON precip. |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Adıyaman | −0.0541 | −0.3828 | +0.3652 | +0.1213 | +0.8137 | 0.0000 | +0.0203 | +0.0337 | +0.0637 | +0.0465 | +1.2479 | +0.5021 | −0.0573 | −0.0950 |
| Batman | −0.3333 | −0.1550 | +0.1667 | +0.1188 | +0.3000 | −0.3828 | +0.0410 | +0.0412 | +0.0568 | +0.0493 | +0.4633 | +1.2048 | −0.0800 | +0.0547 |
| Diyarbakır | −0.1890 | −0.1144 | +0.0952 | +0.1667 | +0.1972 | −0.3077 | +0.0346 | +0.0412 | +0.0581 | +0.0513 | +0.2076 | +0.4973 | −0.0765 | −0.2928 |
| Gaziantep | −0.1818 | −0.1667 | +0.0851 | +0.1071 | +0.2764 | −0.3868 | +0.0282 | +0.0426 | +0.0535 | +0.0471 | +0.6026 | +0.2710 | +0.0530 | −0.4590 |
| Kilis | −0.5000 | −0.2759 | +0.1790 | +0.2000 | +0.3636 | −0.6667 | +0.0279 | +0.0467 | +0.0479 | +0.0449 | +1.6501 | −0.0716 | +0.2027 | −0.4431 |
| Mardin | −0.1905 | −0.1429 | +0.1250 | +0.1030 | +0.2857 | −0.3239 | +0.0359 | +0.0434 | +0.0562 | +0.0482 | +0.1444 | +0.3187 | −0.0407 | −0.1219 |
| Siirt | −0.2000 | −0.1429 | +0.2000 | +0.1250 | +0.3333 | −0.3012 | +0.0447 | +0.0411 | +0.0572 | +0.0508 | +1.2455 | +1.7749 | −0.1180 | +0.1029 |
| Şanlıurfa | −0.3636 | −0.1972 | +0.3077 | +0.1765 | +0.5000 | −0.4719 | +0.0312 | +0.0368 | +0.0537 | +0.0499 | +1.1441 | +0.9038 | −0.0052 | +0.1180 |
| Şırnak | −0.2795 | −0.1250 | +0.1371 | +0.2205 | +0.2857 | −0.2500 | +0.0429 | +0.0426 | +0.0570 | +0.0519 | +0.6852 | +1.8084 | −0.0430 | +0.2621 |

*Seasonal timing and duration slopes are expressed in days yr⁻¹. Temperature slopes are expressed in °C yr⁻¹. Precipitation slopes are expressed in mm yr⁻¹.*

### 5.5.1. Interpretation of Province-Level Trends

The provincial Sen's slope matrix reveals that seasonal warming is widespread but not spatially uniform in magnitude.

- **Adıyaman:** The summer-duration slope is +0.8137 days yr⁻¹, the largest value in the provincial matrix. The summer-onset slope is −0.3828 days yr⁻¹, while summer termination has a positive slope of +0.3652 days yr⁻¹.
- **Batman:** Summer duration increases at +0.3000 days yr⁻¹. Seasonal temperature slopes are positive in all four seasons, with the strongest value in summer (+0.0568 °C yr⁻¹).
- **Diyarbakır:** Summer duration increases at +0.1972 days yr⁻¹. Summer temperature has a slope of +0.0581 °C yr⁻¹, while autumn temperature increases at +0.0513 °C yr⁻¹.
- **Gaziantep:** Summer duration increases at +0.2764 days yr⁻¹. The summer temperature slope is +0.0535 °C yr⁻¹.
- **Kilis:** Winter duration has a negative slope of −0.6667 days yr⁻¹. Summer temperature increases at +0.0479 °C yr⁻¹. Its precipitation trends show contrasting seasonal directions.
- **Mardin:** Summer duration increases at +0.2857 days yr⁻¹. All four seasonal temperature slopes are positive.
- **Siirt:** The summer temperature slope is +0.0572 °C yr⁻¹. Spring precipitation has a relatively high positive slope of +1.7749 mm yr⁻¹.
- **Şanlıurfa:** Summer duration increases at +0.5000 days yr⁻¹. Summer temperature increases at +0.0537 °C yr⁻¹, while summer precipitation has a slightly negative slope.
- **Şırnak:** Summer duration increases at +0.2857 days yr⁻¹. Autumn temperature increases at +0.0519 °C yr⁻¹, and spring precipitation has a positive slope of +1.8084 mm yr⁻¹.

These province-level results reinforce the distinction between a spatially coherent thermal signal and a more heterogeneous precipitation response.

---

## 5.6. Comparison Between Analysis Periods

The comparison between P1 (1981–1995) and P3 (2011–2025) provides a direct assessment of the magnitude of climatic differences between the beginning and end of the study period.

### Table 6. Period differences (P3 − P1), ANOVA significance, and effect sizes

| Province | Δ Summer duration (days) | p / η² | Δ Winter duration (days) | p / η² | Δ DJF temperature (°C) | p / η² | Δ JJA temperature (°C) | p / η² | Δ DJF precipitation (mm) | p / η² | Δ MAM precipitation (mm) | p / η² |
|---|---:|---|---:|---|---:|---|---:|---|---:|---|---:|---|
| Adıyaman | +20.07 | 0.0094 / 0.199 | −2.33 | 0.3066 / 0.055 | +0.95 | 0.3092 / 0.056 | +1.83 | <0.0001 / 0.439 | +64.33 | 0.0277 / 0.160 | +27.13 | 0.3789 / 0.045 |
| Batman | +7.40 | 0.0794 / 0.114 | −10.87 | 0.0133 / 0.186 | +1.26 | 0.0755 / 0.118 | +1.73 | <0.0001 / 0.478 | +20.89 | 0.1045 / 0.104 | +47.13 | 0.0936 / 0.107 |
| Diyarbakır | +3.93 | 0.5769 / 0.026 | −8.47 | 0.0512 / 0.132 | +1.21 | 0.0957 / 0.108 | +1.78 | <0.0001 / 0.459 | +14.93 | 0.4886 / 0.034 | +24.26 | 0.6039 / 0.024 |
| Gaziantep | +3.67 | 0.6587 / 0.020 | −11.40 | 0.0224 / 0.165 | +0.99 | 0.1075 / 0.103 | +1.67 | <0.0001 / 0.399 | +37.71 | 0.3469 / 0.050 | +32.73 | 0.1969 / 0.074 |
| Kilis | +8.87 | 0.2419 / 0.065 | −18.93 | 0.0019 / 0.258 | +1.05 | 0.0587 / 0.129 | +1.41 | <0.0001 / 0.392 | +68.15 | 0.1086 / 0.103 | +19.91 | 0.3325 / 0.051 |
| Mardin | +6.47 | 0.2223 / 0.069 | −9.20 | 0.0123 / 0.189 | +1.30 | 0.0427 / 0.143 | +1.75 | <0.0001 / 0.498 | +6.87 | 0.7527 / 0.014 | +25.53 | 0.2722 / 0.060 |
| Siirt | +7.60 | 0.0913 / 0.108 | −7.87 | 0.0378 / 0.144 | +1.37 | 0.0359 / 0.150 | +1.71 | <0.0001 / 0.505 | +33.96 | 0.0420 / 0.143 | +64.71 | 0.0030 / 0.241 |
| Şanlıurfa | +11.53 | 0.0180 / 0.174 | −13.80 | 0.0234 / 0.164 | +1.11 | 0.0668 / 0.124 | +1.61 | <0.0001 / 0.396 | +66.96 | 0.0418 / 0.143 | +52.83 | 0.0145 / 0.183 |
| Şırnak | +6.60 | 0.1014 / 0.103 | −6.27 | 0.0194 / 0.171 | +1.37 | 0.0130 / 0.191 | +1.72 | <0.0001 / 0.550 | +20.71 | 0.2132 / 0.073 | +61.95 | 0.0022 / 0.252 |

### 5.6.1. Summer Duration

Summer duration increases in all nine provinces.

The largest difference is observed in Adıyaman (+20.07 days), followed by Şanlıurfa (+11.53 days) and Kilis (+8.87 days).

The ANOVA results indicate statistically significant differences in Adıyaman (p = 0.0094) and Şanlıurfa (p = 0.0180). The other provinces show positive differences, but their reported p-values do not reach the 0.05 significance threshold.

### 5.6.2. Winter Duration

Winter duration decreases in all nine provinces.

The largest decrease occurs in Kilis (−18.93 days), followed by Şanlıurfa (−13.80 days) and Gaziantep (−11.40 days).

Statistically significant differences are reported for Batman, Gaziantep, Kilis, Mardin, Siirt, Şanlıurfa, and Şırnak.

### 5.6.3. Winter Temperature

Winter temperature increases in all nine provinces.

The largest differences are observed in Siirt and Şırnak (+1.37 °C), followed by Mardin (+1.30 °C) and Batman (+1.26 °C).

Statistically significant differences are reported for Mardin, Siirt, and Şırnak.

### 5.6.4. Summer Temperature

Summer temperature increases in every province.

The largest difference is observed in Adıyaman (+1.83 °C), followed by Diyarbakır (+1.78 °C), Mardin (+1.75 °C), Batman (+1.73 °C), and Şırnak (+1.72 °C).

All nine provinces have reported ANOVA p-values below 0.0001. The effect sizes range from 0.392 to 0.550, indicating substantial differences between the first and final analysis periods.

### 5.6.5. Winter and Spring Precipitation

Winter precipitation differences are positive in all nine provinces. The largest differences are observed in Kilis (+68.15 mm), Şanlıurfa (+66.96 mm), and Adıyaman (+64.33 mm).

Spring precipitation differences are also positive in all nine provinces in the period-comparison output. The largest values occur in Şırnak (+61.95 mm), Siirt (+64.71 mm), and Şanlıurfa (+52.83 mm).

However, precipitation differences should be interpreted cautiously because statistical significance is not consistent across the provinces.

**Figure 27. Summer-onset period comparison**

![Summer onset period comparison](Fig7_01_summer_onset_Academic_EN.png)

The figure compares the timing of summer onset between the analysis periods. The overall pattern supports an earlier onset tendency, although the magnitude differs between provinces.

**Figure 28. Summer termination period comparison**

![Summer termination period comparison](Fig7_02_summer_end_Academic_EN.png)

The figure illustrates the change in summer termination dates. Later summer termination contributes to the increase in summer duration.

**Figure 29. Summer-duration period comparison**

![Summer duration period comparison](Fig7_03_summer_dur_Academic_EN.png)

The figure demonstrates that summer duration increases across the nine provinces. Adıyaman and Şanlıurfa show particularly pronounced differences.

**Figure 30. Winter-duration period comparison**

![Winter duration period comparison](Fig7_04_winter_dur_Academic_EN.png)

The figure illustrates the reduction in winter duration. The strongest decrease occurs in Kilis, followed by Şanlıurfa and Gaziantep.

**Figure 31. Spring-onset period comparison**

![Spring onset period comparison](Fig7_05_spring_onset_Academic_EN.png)

The figure presents differences in spring onset. The negative regional Sen's slope indicates an earlier spring-onset tendency.

**Figure 32. Autumn-onset period comparison**

![Autumn onset period comparison](Fig7_06_autumn_onset_Academic_EN.png)

The figure illustrates changes in autumn transition timing. Its interpretation provides a broader seasonal context for the observed expansion of summer conditions.

**Figure 33. Winter temperature comparison**

![Winter temperature comparison](Fig7_07_T2M_DJF_Academic_EN.png)

The figure demonstrates positive winter temperature differences in all nine provinces. The largest reported differences occur in Siirt and Şırnak.

**Figure 34. Spring temperature comparison**

![Spring temperature comparison](Fig7_08_T2M_MAM_Academic_EN.png)

The figure presents spring temperature changes. The regional trend analysis indicates a positive spring warming tendency across the nine provinces.

**Figure 35. Summer temperature comparison**

![Summer temperature comparison](Fig7_09_T2M_JJA_Academic_EN.png)

The figure provides one of the strongest results of the study. Summer temperature increases in all nine provinces, with period differences ranging from +1.41 °C to +1.83 °C.

**Figure 36. Autumn temperature comparison**

![Autumn temperature comparison](Fig7_10_T2M_SON_Academic_EN.png)

The figure illustrates the increase in autumn temperature. This result indicates that warming is not confined to the hottest months of the year.

**Figure 37. Winter precipitation comparison**

![Winter precipitation comparison](Fig7_11_PREC_DJF_Academic_EN.png)

The figure presents differences in winter precipitation. All nine provinces show positive P3–P1 differences, although the statistical strength varies.

**Figure 38. Spring precipitation comparison**

![Spring precipitation comparison](Fig7_12_PREC_MAM_Academic_EN.png)

The figure illustrates spring precipitation differences. The positive differences in the period comparison suggest an increase in spring precipitation, but the trend analysis indicates spatial variability.

**Figure 39. Summer precipitation comparison**

![Summer precipitation comparison](Fig7_13_PREC_JJA_Academic_EN.png)

The figure evaluates summer precipitation differences. These results should be considered together with the weak negative regional Sen's slope and the absence of significant provincial Mann–Kendall results.

**Figure 40. Autumn precipitation comparison**

![Autumn precipitation comparison](Fig7_14_PREC_SON_Academic_EN.png)

The figure illustrates autumn precipitation variability. The regional trend results indicate a spatially mixed pattern rather than a consistent regional increase or decrease.

**Figure 41. Twenty-percent precipitation accumulation date**

![P20 accumulation date](Fig7_15_p20_doy_Academic_EN.png)

The figure evaluates the timing at which 20% of annual precipitation is accumulated. Changes in this date may indicate modifications in the early part of the annual precipitation cycle.

**Figure 42. Fifty-percent precipitation accumulation date**

![P50 accumulation date](Fig7_16_p50_doy_Academic_EN.png)

The figure presents the date at which half of annual precipitation is accumulated. This indicator provides information about the temporal concentration of annual precipitation.

**Figure 43. Eighty-percent precipitation accumulation date**

![P80 accumulation date](Fig7_17_p80_doy_Academic_EN.png)

The figure evaluates the timing of 80% annual precipitation accumulation. It complements P20 and P50 by representing the later stages of the annual precipitation accumulation process.

**Figure 44. Effect sizes of seasonal timing changes**

![Timing effect sizes](Fig7_18_Shift_EffectSize_Timing_EN.png)

The figure compares the magnitude of changes in seasonal timing. It provides a useful distinction between statistically detectable changes and changes with larger practical magnitude.

**Figure 45. Effect sizes of seasonal climate changes**

![Seasonal effect sizes](Fig7_19_Shift_EffectSize_Seasonal_EN.png)

The figure summarizes effect sizes associated with seasonal climate variables. The summer temperature differences provide particularly strong evidence of changes between the first and final analysis periods.

---

## 5.7. Regional Synthesis

The regional synthesis integrates seasonal trends, thermal-season indicators, precipitation accumulation dates, and multivariate results.

### 5.7.1. Seasonal Timing Trends

The regional mean Sen's slopes indicate:

| Indicator | Regional mean Sen's slope |
|---|---:|
| Spring onset | −0.2546 days yr⁻¹ |
| Summer onset | −0.1892 days yr⁻¹ |
| Summer termination | +0.1846 days yr⁻¹ |
| Autumn onset | +0.1488 days yr⁻¹ |
| Summer duration | +0.3728 days yr⁻¹ |
| Winter duration | −0.3434 days yr⁻¹ |

The results indicate an earlier spring and summer onset, later summer termination, and an expansion of summer duration.

The combination of earlier onset and later termination is particularly important because it indicates that the seasonal thermal calendar is changing at both boundaries of the summer period.

### 5.7.2. Precipitation Accumulation Dates

The regional mean slopes for annual precipitation accumulation dates are:

| Indicator | Regional mean Sen's slope |
|---|---:|
| P20 date | −0.0826 days yr⁻¹ |
| P50 date | −0.0945 days yr⁻¹ |
| P80 date | +0.0732 days yr⁻¹ |

The corresponding provincial trend directions are spatially mixed.

These findings suggest that the temporal distribution of precipitation cannot be adequately described by annual precipitation totals alone. The timing of accumulated precipitation provides an additional dimension for understanding hydroclimatic variability.

The absence of province-level numerical P20, P50, and P80 values in the summarized results means that these indicators are interpreted at the regional level here. The figures and the Stage8 workbook should be consulted for their detailed province-specific values.

### 5.7.3. Principal Component Analysis

PCA identifies three clusters:

| Cluster | Provinces | PC1 | PC2 |
|---|---|---:|---:|
| Cluster 1 | Adıyaman | −2.012 | +5.813 |
| Cluster 2 | Batman | −1.417 | −1.004 |
| Cluster 2 | Diyarbakır | −0.817 | −1.478 |
| Cluster 2 | Gaziantep | +1.870 | −0.106 |
| Cluster 2 | Mardin | −0.176 | −0.887 |
| Cluster 2 | Siirt | −2.667 | −0.959 |
| Cluster 2 | Şanlıurfa | +1.155 | +0.571 |
| Cluster 2 | Şırnak | −1.495 | −2.373 |
| Cluster 3 | Kilis | +5.560 | +0.422 |

Adıyaman and Kilis are separated from the main provincial group in the PCA configuration.

The remaining seven provinces form the second cluster, suggesting relatively greater multivariate similarity under the selected PCA inputs.

The distinct position of Adıyaman should be interpreted cautiously because its reported annual mean temperature is substantially lower than those of the other provinces. This difference may influence the PCA structure and should be checked against the original data and station or grid-point metadata.

PCA clusters represent statistical similarity in the variables included in the analysis. They do not, by themselves, establish identical climatic processes or causal relationships.

**Figure 46. Regional summer-onset comparison**

![Regional summer onset](Fig8_01_Summer_Onset_Comparison_EN.png)

The figure provides a regional comparison of summer-onset timing and helps identify spatial differences in the beginning of the thermally defined summer period.

**Figure 47. Summer-duration trends**

![Summer duration trends](Fig8_02_Summer_Duration_Trends_EN.png)

The figure presents the spatial pattern of summer-duration changes. The positive regional mean Sen's slope confirms an overall expansion of the thermally defined summer period.

**Figure 48. Winter-duration trends**

![Winter duration trends](Fig8_03_Winter_Duration_Trends_EN.png)

The figure illustrates the regional tendency toward shorter winter duration. The negative regional mean Sen's slope is consistent with the period-comparison results.

**Figure 49. Spring and autumn transitions**

![Spring and autumn transitions](Fig8_04_Spring_Autumn_Transitions_EN.png)

The figure provides a comparative view of the transition dates at the beginning and end of the warm season. It is important for understanding the broader restructuring of the annual thermal calendar.

**Figure 50. Precipitation accumulation dates**

![Precipitation accumulation dates](Fig8_05_Precip_Accumulation_Dates_EN.png)

The figure illustrates the temporal distribution of cumulative annual precipitation. P20, P50, and P80 provide complementary indicators of the timing of annual precipitation accumulation.

**Figure 51. Seasonal temperature heatmap**

![Seasonal temperature heatmap](Fig8_06_Seasonal_Temp_Heatmap_EN.png)

The heatmap provides an integrated comparison of seasonal temperature characteristics across provinces. It visually reinforces the widespread positive seasonal temperature tendencies identified by the trend analysis.

**Figure 52. Seasonal precipitation heatmap**

![Seasonal precipitation heatmap](Fig8_07_Seasonal_Precip_Heatmap_EN.png)

The figure highlights the spatial heterogeneity of seasonal precipitation. Unlike temperature, precipitation does not exhibit a uniformly increasing or decreasing pattern across all seasons and provinces.

**Figure 53. Regional PCA clusters**

![Regional PCA clusters](Fig8_08_Regional_PCA_Clusters_EN.png)

The PCA figure illustrates the multivariate grouping of the nine provinces. Adıyaman and Kilis occupy separate positions, whereas the other seven provinces form the larger central cluster.

**Figure 54. Regional consensus and agreement**

![Regional consensus](Fig8_09_Regional_Consensus_Agreement_EN.png)

The regional consensus figure integrates the direction and consistency of the observed trends. It demonstrates the contrast between coherent seasonal warming and more heterogeneous precipitation changes.

---

# 6. Discussion

## 6.1. Thermal-Season Redistribution

One of the most important findings is the expansion of the thermally defined summer period across all nine provinces.

The regional mean summer-duration slope is +0.3728 days yr⁻¹, while winter duration shows a negative slope of −0.3434 days yr⁻¹.

The period comparison further indicates that summer duration increases in every province, with the largest increase in Adıyaman (+20.07 days).

These findings suggest that regional climatic change is expressed not only through increasing temperature but also through a restructuring of the annual thermal calendar.

Earlier summer onset and later summer termination represent two complementary mechanisms contributing to summer expansion.

## 6.2. Seasonal Asymmetry of Warming

The regional temperature trends are not equally distributed across the four seasons.

Summer has the strongest warming tendency (+0.0560 °C yr⁻¹), followed by autumn (+0.0489 °C yr⁻¹), spring (+0.0410 °C yr⁻¹), and winter (+0.0341 °C yr⁻¹).

This seasonal asymmetry is important because it indicates that the magnitude of warming varies throughout the annual cycle.

The period comparison provides additional evidence: summer temperature increases by between +1.41 °C and +1.83 °C across the nine provinces between P1 and P3.

## 6.3. Precipitation Redistribution

Precipitation trends show a more complex pattern.

Winter and spring precipitation have positive regional mean Sen's slopes, whereas summer and autumn show weak negative tendencies.

However, the Mann–Kendall results indicate that these precipitation changes are not statistically consistent across all provinces.

The contrast between seasonal temperature consistency and precipitation heterogeneity is one of the central findings of this study.

It also demonstrates why annual precipitation totals alone may be insufficient for assessing regional hydroclimatic change.

## 6.4. Spatial Differences Between Provinces

The province-level analysis reveals several distinct characteristics:

- Adıyaman exhibits the largest period-based summer-duration increase and a distinct PCA position.
- Kilis has the largest period-based winter-duration reduction and a separate PCA position.
- Şanlıurfa has the highest annual mean temperature and the highest precipitation CV.
- Batman has the highest annual mean precipitation and the lowest precipitation CV.
- Siirt and Şırnak exhibit relatively high positive spring precipitation Sen's slopes.
- Diyarbakır and Gaziantep show positive summer warming alongside more moderate changes in summer duration.

These differences demonstrate that the regional climate response is not spatially uniform.

## 6.5. Robustness of Thermal-Season Results

The MA5–MA7 comparison indicates relatively small differences in seasonal estimates.

However, the alternative temperature-threshold scenarios produce substantially different summer-duration estimates.

This distinction is methodologically important.

The moving-average comparison evaluates sensitivity to temporal smoothing, whereas the threshold scenarios evaluate sensitivity to the operational definition of a thermal season.

The two forms of sensitivity should therefore be interpreted separately.

## 6.6. Implications for Environmental and Hydroclimatic Research

The expansion of thermally defined summer conditions may have implications for:

- Agricultural growing-season conditions.
- Seasonal water demand.
- Evaporative pressure.
- Soil-moisture dynamics.
- Ecosystem seasonal functioning.
- Heat-related environmental risks.
- Seasonal planning of water resources.

These are potential implications of the observed climatic patterns. The present analysis does not directly measure agricultural production, soil moisture, streamflow, or ecological responses.

Further research incorporating independent hydrological, agricultural, and ecological observations would be required to quantify those impacts.

---

# 7. Main Scientific Findings

The principal findings can be summarized as follows:

1. All nine provinces exhibit positive seasonal temperature Sen's slopes in winter, spring, summer, and autumn.
2. Summer has the strongest regional warming trend, with a mean Sen's slope of +0.0560 °C yr⁻¹.
3. The regional summer-duration slope is +0.3728 days yr⁻¹.
4. The regional winter-duration slope is −0.3434 days yr⁻¹.
5. Summer duration increases in all nine provinces between P1 and P3.
6. Adıyaman has the largest period-based summer-duration increase (+20.07 days).
7. Kilis has the largest period-based winter-duration reduction (−18.93 days).
8. Summer temperature increases by +1.41 to +1.83 °C across the nine provinces between P1 and P3.
9. The reported summer-temperature period differences are statistically significant in all nine provinces (ANOVA p < 0.0001).
10. Winter and spring precipitation show positive regional mean tendencies, but provincial statistical significance is limited.
11. Summer and autumn precipitation trends are weak or spatially mixed.
12. PCA identifies Adıyaman and Kilis as separate clusters, while the remaining seven provinces form a larger cluster.
13. Alternative thermal thresholds substantially influence estimated summer duration, demonstrating the importance of sensitivity analysis.
14. The overall findings indicate that climatic change in Southeastern Türkiye involves both thermal intensification and temporal redistribution of seasonal conditions.

---

# 8. Limitations and Data-Quality Considerations

Several limitations should be considered when interpreting the results.

### 8.1. Gridded Climate Data

NASA POWER provides gridded climate information. Its values may differ from observations recorded at individual meteorological stations. Therefore, the results should be interpreted as grid-based climatic estimates rather than direct station observations.

### 8.2. Thermal-Season Definitions

Thermal-season dates depend on the selected moving-average procedure and temperature thresholds. The sensitivity analysis addresses this issue, but the results remain conditional on the operational definitions used.

### 8.3. Precipitation Variability

Precipitation is inherently more spatially heterogeneous than temperature. Consequently, provincial precipitation trends may differ substantially even when the regional mean indicates a common direction.

### 8.4. Statistical Significance and Effect Size

A statistically significant result does not necessarily imply a large practical effect. Similarly, a relatively large difference may not reach statistical significance. Both p-values and effect sizes should therefore be considered together.

### 8.5. Adıyaman Temperature Statistics

The reported annual mean temperature for Adıyaman (10.78 °C) is substantially lower than the values for the other eight provinces (14.61–17.52 °C).

This difference should be checked against the original NASA POWER extraction coordinates, data processing procedures, variable definitions, and annual aggregation before the final results are submitted for publication.

### 8.6. Interpretation of PCA

PCA clusters depend on the selected input variables and their standardization. The clusters should be regarded as descriptive multivariate groupings rather than definitive climatic classifications.

### 8.7. Causal Attribution

The statistical trends identified in this study describe temporal changes and associations. They do not independently establish the causal contribution of anthropogenic climate change or other external drivers.

---

# 9. Conclusion

This study provides an integrated assessment of climatic seasonality and the temporal redistribution of thermal and precipitation regimes across nine provinces in Southeastern Türkiye during 1981–2025.

The results indicate a strong and spatially consistent warming signal. Summer exhibits the highest regional temperature trend, followed by autumn, spring, and winter. At the same time, the thermally defined summer period becomes longer, while winter duration generally decreases.

The most important seasonal result is the combination of earlier summer onset and later summer termination. This pattern indicates that the annual thermal calendar is undergoing a redistribution rather than simply experiencing a uniform increase in temperature.

The precipitation analysis reveals a different spatial structure. Winter and spring show positive regional mean tendencies, while summer and autumn precipitation trends are weak or spatially mixed. This contrast demonstrates that temperature and precipitation do not respond uniformly across the region.

The province-level results further reveal important differences. Adıyaman and Şanlıurfa exhibit particularly large increases in summer duration, whereas Kilis shows the strongest reduction in winter duration. Şanlıurfa also combines the highest annual mean temperature with the highest relative precipitation variability.

The PCA results identify distinct multivariate positions for Adıyaman and Kilis, while the remaining seven provinces form a larger statistical group.

Overall, the findings demonstrate that climatic change in Southeastern Türkiye is characterized by three interconnected features:

1. **Seasonal warming:** Increasing temperatures across all four seasons.
2. **Thermal-season redistribution:** Earlier warm-season onset, later summer termination, longer summer duration, and generally shorter winter conditions.
3. **Hydroclimatic heterogeneity:** Seasonally and spatially variable precipitation changes.

The study contributes to regional climatology by combining conventional climate trend analysis with thermal-season timing, duration, threshold sensitivity, precipitation accumulation timing, and multivariate provincial comparison.

The results provide a basis for future research on climatic seasonality, regional hydroclimatic variability, and climate-sensitive environmental planning in Southeastern Türkiye.

---

## 10. Repository Structure

The repository contains the R scripts, graphical outputs, and Excel workbooks used in the analysis.

### R Scripts

The numbered R scripts (`Code1..R` to `Code11..R`) contain the sequential analytical workflow.

### Excel Results

| File | Description |
|---|---|
| `Stage3_Climatological_Baseline_1981_2025.xlsx` | Annual climatological baseline and descriptive statistics |
| `Stage4_Thermal_Seasons_1981_2025.xlsx` | Thermal-season dates and duration indicators |
| `Stage4b_Threshold_Sensitivity_1981_2025.xlsx` | Alternative temperature-threshold scenarios |
| `Stage4c_All_Thermal_Metrics_1981_2025.xlsx` | Comprehensive thermal-season metrics |
| `Stage6_Trend_Analysis_1981_2025.xlsx` | Trend analysis and statistical results |
| `Stage7_Period_Comparison_Academic_1981_2025.xlsx` | Period comparisons, ANOVA results, and effect sizes |
| `Stage8_Regional_Synthesis_1981_2025.xlsx` | Regional synthesis, provincial Sen's slopes, and PCA results |

### Figures

The repository includes figures covering:

- Monthly climatology and annual anomalies.
- Seasonal precipitation shares.
- Thermal-season onset and termination.
- Summer and winter duration.
- Moving-average and threshold sensitivity.
- Seasonal temperature and precipitation trends.
- Pettitt change-point results.
- Period comparisons and effect sizes.
- Precipitation accumulation dates.
- Provincial heatmaps.
- PCA clusters and regional consensus.

All figures are embedded in this README using their existing repository filenames.

---

## 11. Reproducibility

The analyses were conducted in R using a sequential workflow.

The repository provides the R scripts and processed Excel outputs to support examination of the analytical stages and reported results.

For reproducibility, users should retain the original NASA POWER extraction settings, geographical coordinates, temporal coverage, variable definitions, and data-processing procedures when repeating the analysis.

The reported numerical values correspond to the results summarized in the project's Excel outputs.

---

## 12. Data Source

NASA POWER Project.

NASA Prediction of Worldwide Energy Resources (POWER).

https://power.larc.nasa.gov/

---

## 13. Author

**Prepared by: Ahmet Solmaz**

Geography | Climatology | Climate Change | Environmental Research

This research project was developed by Ahmet Solmaz as an independent academic research study focusing on climatic variability, seasonal thermal transitions, precipitation redistribution, and regional climate change in Southeastern Türkiye.

**Research period:** 1981–2025  
**Geographical coverage:** Nine provinces in Southeastern Türkiye  
**Primary data source:** NASA POWER  
**Statistical environment:** R

---

*This repository is intended for academic research, methodological transparency, and further investigation of climatic seasonality and regional climate variability.*
