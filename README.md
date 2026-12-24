# Changing Climatic Seasonality and the Temporal Redistribution of Thermal and Precipitation Regimes in Southeastern Türkiye (1981–2025)

**Author:** Ahmet Solmaz  
**Research Area:** Geography | Climatology | Climate Change | Hydroclimatology  
**Study Period:** 1981–2025  
**Study Region:** Southeastern Anatolia, Türkiye  
**Data Source:** NASA POWER  
**Programming Environment:** R  

---

## 1. Research Overview

Climate change is not expressed solely through changes in annual mean temperature and precipitation. It can also alter the timing, duration, intensity, and seasonal distribution of climatic conditions. Changes in the beginning and ending dates of thermal seasons, the extension of warm periods, the shortening of cold periods, and the redistribution of precipitation throughout the year may represent important indicators of regional climatic transformation.

Southeastern Türkiye is a particularly important region for investigating these processes because of its diverse topographical characteristics, continental climatic influences, pronounced seasonal contrasts, and spatial variability in precipitation and temperature.

This research investigates changes in climatic seasonality and the temporal redistribution of thermal and precipitation regimes across nine provinces of Southeastern Türkiye during 1981–2025.

Rather than focusing exclusively on conventional annual climate trends, the study examines whether the temporal structure of regional climate is changing. Particular attention is given to the onset and cessation of thermal seasons, the duration of warm and cold periods, seasonal temperature anomalies, precipitation timing, and changes in the concentration of rainfall throughout the year.

Daily meteorological data obtained from NASA POWER will be processed and analyzed using the R programming environment.

The study aims to provide a comprehensive assessment of whether the seasonal organization of the regional climate has undergone statistically detectable changes over the 45-year investigation period.

## 2. Main Research Question

**Are the beginning, ending, and duration of climatic seasons changing across Southeastern Türkiye, and is precipitation becoming temporally redistributed under recent climatic conditions?**

The research addresses the following questions:

1. Are thermal seasons beginning earlier or later than they did during previous decades?
2. Is the duration of summer increasing across Southeastern Türkiye?
3. Are winter conditions becoming shorter or experiencing changes in their temporal distribution?
4. Are spring and autumn transition periods changing in duration?
5. Is the seasonal distribution of precipitation shifting toward different months?
6. Are the onset and cessation characteristics of the main precipitation season changing?
7. Do the nine provinces exhibit similar seasonal changes, or are distinct regional patterns emerging?
8. Are the observed changes statistically significant, and can identifiable temporal change points be detected?

## 3. Study Area

The study covers nine provinces located in Southeastern Türkiye:

| Province | Study location |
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

The inclusion of all nine provinces allows the investigation of spatial differences in seasonal climatic behavior.

The region contains substantial variations in elevation, topography, continentality, and precipitation characteristics. These geographical differences may influence the timing and duration of thermal and precipitation seasons.

Consequently, the study will evaluate both regional-scale changes and province-specific climatic responses.

## 4. Data Sources and Meteorological Variables

### 4.1. NASA POWER

Daily meteorological data will be retrieved directly from the NASA Prediction of Worldwide Energy Resources (POWER) database.

**Data portal:** https://power.larc.nasa.gov/

The analysis will cover the period from 1 January 1981 to 31 December 2025.

### 4.2. Selected Variables

| Variable | Description | Unit |
|---|---|---|
| T2M | Daily mean air temperature | °C |
| T2M_MAX | Daily maximum air temperature | °C |
| T2M_MIN | Daily minimum air temperature | °C |
| PRECTOTCORR | Corrected precipitation | mm/day |

Temperature variables will be used to characterize thermal seasonality, while precipitation will be used to investigate seasonal rainfall distribution and changes in the timing of wet periods.

The daily data will be aggregated into monthly, seasonal, and annual indicators where appropriate.

### 4.3. Data Processing

The following procedures will be applied:

- Retrieval of daily NASA POWER data using R.
- Identification of missing and invalid observations.
- Verification of date continuity.
- Treatment of leap years and calendar consistency.
- Calculation of daily temperature and precipitation indicators.
- Aggregation into monthly and seasonal datasets.
- Preparation of province-specific time series.
- Quality-control checks before statistical analysis.

NASA POWER provides gridded meteorological estimates rather than direct observations from conventional meteorological stations. Therefore, the findings will be interpreted in the context of the spatial and temporal characteristics of the underlying gridded dataset.

## 5. Methodological Framework

The methodological framework is organized into six complementary analytical components.

### 5.1. Climatic Baseline and Seasonal Characterization

The first stage will establish the general climatic characteristics of each province.

The following indicators will be calculated:

- Annual mean temperature.
- Annual maximum and minimum temperature.
- Monthly mean temperature.
- Monthly precipitation totals.
- Seasonal temperature averages.
- Seasonal precipitation totals.
- Monthly precipitation contribution to annual rainfall.
- Temperature and precipitation anomalies.

The climatological baseline will be used to evaluate the temporal evolution of seasonal climatic conditions.

### 5.2. Thermal Season Onset and Cessation

A central objective of this study is to identify whether the timing of thermal seasons has changed.

Daily mean temperature will be smoothed using a moving-average procedure to reduce short-term fluctuations.

A reproducible temperature-threshold approach will be implemented to identify sustained transitions between thermal conditions.

The methodology will evaluate:

- Spring onset.
- Summer onset.
- Summer cessation.
- Autumn transition.
- Winter onset.
- Duration of warm and cold periods.
- Annual changes in seasonal transition dates.

The temperature thresholds will be defined consistently and tested for sensitivity to alternative threshold choices.

The identification of seasonal transitions will require sustained threshold crossings rather than isolated warm or cold days.

This distinction is important because short-term temperature fluctuations should not be interpreted as genuine seasonal transitions.

**Primary indicators:**

| Indicator | Description |
|---|---|
| Summer onset date | Estimated beginning of the sustained warm season |
| Summer cessation date | Estimated ending of the sustained warm season |
| Summer duration | Number of days between summer onset and cessation |
| Winter duration | Duration of sustained cold-season conditions |
| Spring transition | Timing and duration of the transition toward warmer conditions |
| Autumn transition | Timing and duration of the transition toward colder conditions |

### 5.3. Temporal Redistribution of Precipitation

Changes in annual precipitation totals do not necessarily indicate changes in the temporal organization of rainfall.

For this reason, precipitation will be examined through its monthly and seasonal distribution.

The following indicators will be calculated:

- Monthly precipitation contribution.
- Seasonal precipitation contribution.
- Wet-season duration.
- Rainfall concentration.
- Monthly precipitation anomalies.
- Annual precipitation distribution.
- Changes in the timing of the principal precipitation period.

A cumulative precipitation method will be used to identify the temporal distribution of annual rainfall.

The dates at which 20%, 50%, and 80% of annual precipitation have accumulated will be calculated as complementary indicators of rainfall timing.

The interval between the 20% and 80% accumulation dates will provide an estimate of the period over which the central portion of annual rainfall is received.

These indicators will be examined alongside monthly and seasonal precipitation distributions to avoid interpreting isolated rainfall events as changes in the overall precipitation regime.

### 5.4. Statistical Trend Analysis

The statistical significance and magnitude of changes in seasonal indicators will be evaluated using non-parametric trend analysis.

**Mann–Kendall Trend Test**

The Mann–Kendall test will be used to identify statistically significant monotonic trends in:

- Seasonal mean temperatures.
- Seasonal precipitation totals.
- Summer onset dates.
- Summer cessation dates.
- Summer duration.
- Winter duration.
- Precipitation accumulation dates.
- Wet-season duration.

**Sen's Slope Estimator**

Sen's slope will quantify the magnitude and direction of detected trends.

For example, changes in seasonal onset and cessation dates will be expressed in days per year or days per decade.

**Pettitt Change-Point Test**

The Pettitt test will be used to identify potential abrupt changes in seasonal indicators.

Detected change points will be evaluated in relation to changes in the timing and duration of thermal and precipitation seasons.

Where serial dependence may influence trend-test significance, appropriate autocorrelation diagnostics and modified trend-test procedures will be considered.

### 5.5. Interannual Variability and Seasonal Anomalies

The study will also investigate whether seasonal climatic variability has changed over time.

The following procedures will be applied:

- Calculation of seasonal temperature anomalies.
- Calculation of seasonal precipitation anomalies.
- Standardized seasonal indicators.
- Decadal comparisons.
- Rolling averages.
- Comparison of early and late study periods.
- Evaluation of changes in interannual variability.

The investigation will compare the periods 1981–1995, 1996–2010, and 2011–2025.

These comparisons will help identify whether recent decades exhibit different seasonal characteristics from earlier decades.

### 5.6. Regional Comparison

The final analytical component will compare seasonal changes across all nine provinces.

The comparison will focus on:

- Differences in summer onset.
- Changes in summer duration.
- Differences in winter duration.
- Changes in spring and autumn transitions.
- Shifts in precipitation accumulation dates.
- Changes in seasonal rainfall contributions.
- Spatial differences in temperature and precipitation trends.

This component will identify whether the observed changes represent a relatively uniform regional pattern or geographically differentiated climatic responses.

## 6. Statistical Methods

The principal statistical methods are summarized below.

| Method | Research application |
|---|---|
| Descriptive statistics | Characterization of seasonal climatic conditions |
| Moving averages | Identification of long-term seasonal transitions |
| Temperature-threshold analysis | Estimation of thermal season onset and cessation |
| Cumulative precipitation analysis | Identification of rainfall timing |
| Mann–Kendall | Detection of monotonic trends |
| Sen's Slope | Estimation of trend magnitude |
| Pettitt test | Identification of potential change points |
| Anomaly analysis | Evaluation of interannual variability |
| Decadal comparison | Assessment of differences between climatic periods |
| Autocorrelation diagnostics | Evaluation of temporal dependence |

All statistical procedures will be conducted using R.

## 7. Expected Scientific Contributions

The research is designed to contribute to regional climatology through an integrated assessment of thermal and precipitation seasonality.

Its principal scientific contributions are expected to include:

**1. Beyond annual temperature trends**

The study will examine whether regional warming is accompanied by changes in the timing and duration of thermal seasons.

**2. Quantification of seasonal duration**

The research will evaluate whether sustained warm periods are becoming longer and cold-season periods are changing in duration.

**3. Identification of precipitation redistribution**

The study will investigate whether rainfall is becoming concentrated in different parts of the year, even where annual precipitation trends are weak or statistically insignificant.

**4. Integration of thermal and precipitation seasonality**

By analyzing temperature and precipitation together, the research will provide a broader interpretation of seasonal climatic transformation.

**5. Provincial-scale comparison**

The inclusion of nine provinces will help identify differences in climatic responses within Southeastern Türkiye.

**6. Reproducible climate analysis**

The complete analytical workflow will be developed in R, allowing the data-processing and statistical procedures to be reproduced and extended.

## 8. Planned Figures and Visualizations

All figures will be generated in R and uploaded to the repository.

### Figure 1. Study Region and Data Coverage

Overview of the nine study provinces and the 1981–2025 investigation period.

### Figure 2. Long-Term Temperature Evolution

Annual and seasonal temperature variations across the study region.

### Figure 3. Monthly and Seasonal Precipitation Distribution

Changes in monthly and seasonal rainfall contributions.

### Figure 4. Thermal Season Onset and Cessation

Temporal evolution of estimated spring, summer, autumn, and winter transitions.

### Figure 5. Changes in Summer Duration

Annual variations in summer duration for all nine provinces.

### Figure 6. Changes in Winter Duration

Temporal changes in the duration of cold-season conditions.

### Figure 7. Precipitation Accumulation Dates

Changes in the dates corresponding to 20%, 50%, and 80% of annual precipitation accumulation.

### Figure 8. Seasonal Temperature Trends

Province-specific Mann–Kendall statistics and Sen's slope estimates.

### Figure 9. Seasonal Precipitation Trends

Spatial and temporal differences in seasonal precipitation trends.

### Figure 10. Pettitt Change-Point Analysis

Potential structural changes in seasonal indicators.

### Figure 11. Decadal Comparison

Comparison of seasonal climatic characteristics across three periods: 1981–1995, 1996–2010, and 2011–2025.

### Figure 12. Regional Seasonal Comparison

Integrated comparison of thermal and precipitation seasonality across all nine provinces.

## 9. Repository Structure

The repository will be organized as follows:

```text
Changing-Climatic-Seasonality-Southeastern-Turkiye/
│
├── README.md
│
├── data/
│   ├── raw/
│   ├── processed/
│   └── seasonal_indicators/
│
├── scripts/
│   ├── 01_nasa_power_download.R
│   ├── 02_data_quality_control.R
│   ├── 03_climatic_baseline.R
│   ├── 04_thermal_season_detection.R
│   ├── 05_precipitation_seasonality.R
│   ├── 06_trend_analysis.R
│   ├── 07_change_point_analysis.R
│   ├── 08_decadal_comparison.R
│   └── 09_regional_comparison.R
│
├── results/
│   ├── tables/
│   ├── figures/
│   └── statistical_outputs/
│
└── documentation/
    └── methodology.md
```

## 10. Results and Interpretation

This section will be updated after the completion of the statistical analyses.

Numerical results will be reported separately for each province and for the regional assessment.

The final results will include:

- Changes in summer onset dates.
- Changes in summer cessation dates.
- Trends in summer duration.
- Changes in winter duration.
- Changes in spring and autumn transition dates.
- Changes in precipitation accumulation dates.
- Seasonal temperature trend statistics.
- Seasonal precipitation trend statistics.
- Pettitt change-point dates and significance levels.
- Comparisons among the nine provinces.

For each indicator, the analysis will report the estimated trend magnitude, statistical significance, and relevant temporal characteristics.

No numerical findings will be reported before the corresponding analyses have been completed and verified.

## 11. Limitations and Data Considerations

Several methodological considerations will be taken into account.

First, NASA POWER provides gridded meteorological estimates. Its values should not be interpreted as direct measurements from individual meteorological stations.

Second, the estimated onset and cessation dates of thermal seasons depend on the selected temperature thresholds and persistence criteria. Sensitivity analyses will therefore be performed.

Third, precipitation is characterized by substantial day-to-day variability. Consequently, the identification of precipitation-season timing will be supported by multiple complementary indicators.

Finally, statistical trends and detected change points will be interpreted cautiously. A statistically significant temporal change does not, by itself, establish a specific causal mechanism.

## 12. Reproducibility and Software

The research will be implemented using R.

The main analytical packages may include:

- `nasapower` — NASA POWER data retrieval.
- `dplyr` — Data manipulation.
- `tidyr` — Data organization.
- `lubridate` — Date and calendar operations.
- `ggplot2` — Scientific visualization.
- `trend` — Non-parametric trend analysis.
- `Kendall` — Mann–Kendall procedures.
- `zyp` — Sen's slope estimation.
- `changepoint` — Change-point analysis.
- `zoo` — Moving averages and time-series processing.
- `readr` — Data import and export.
- `openxlsx` — Excel output generation.

Package selection and statistical implementations will be finalized during the analytical workflow.

## 13. Conclusion

This research aims to investigate whether climatic seasonality across Southeastern Türkiye has undergone significant temporal transformation during 1981–2025.

By integrating thermal season detection, precipitation timing, trend analysis, change-point identification, and province-level comparisons, the study moves beyond conventional assessments based exclusively on annual temperature and precipitation averages.

Its central contribution is the investigation of the temporal organization of climate: when seasons begin, how long they persist, when they end, and how precipitation is distributed throughout the year.

Understanding these processes is important for regional climatology, climate-change assessment, agricultural planning, and the evaluation of environmental sensitivity to changing seasonal conditions.

The research will provide a reproducible statistical framework for examining climatic seasonality and its temporal redistribution in Southeastern Türkiye.

---

## Author

**Ahmet Solmaz**

Geography | Climatology | Climate Variability and Change | Environmental Geography

Dicle University — Geography Teaching (2018–2022)  
Harran University — Master's Degree in Geography (2023–2026)

**Research focus:** Climatic variability, seasonal climate transitions, temperature anomalies, precipitation regimes, hydroclimatic change, and statistical climate analysis.

---

*This repository is an ongoing academic research project. Numerical findings, figures, and statistical interpretations will be added as the analyses are completed and validated.*
