# Swiss River Influence — sustainability analytics

Historical HSLU team coursework studying weather, snow, precipitation and water-related time series in Switzerland. The [team project report](Team_2_Project_Report.pdf), original scripts and original data artifacts remain intact. Individual contributions and underlying source licenses have not been independently established; this repository should not be presented as solely individual work.

## Independent river-temperature monitoring example

The AI-assisted extension in `research/` is a separate, base-R demonstration of station-level measurement quality and next-day river-temperature forecasting. It neither consumes nor republishes the original team datasets. It does not model a real Swiss river.

From the repository root, using R 4.5.2 (CI version):

```bash
Rscript tests/test_river_temperature.R
Rscript research/run.R
# Optional CSV exports (overwrites prior files in output/):
Rscript research/run.R output
```

### Data contract and provenance

The deterministic generator creates two fictitious stations over 1,095 daily calendar dates (2021–2023) with seasonal air temperatures, intermittent rainfall, simplified discharge and an autoregressive river-temperature response. Values are constructed by code and are not calibrated to a real catchment. Deliberate missing observations and three absent station days demonstrate quality checks.

| Column | Meaning |
| --- | --- |
| station, date | Unique station/day key |
| water_c | Daily river temperature in degrees Celsius |
| air_c | Daily air temperature in degrees Celsius |
| rain_mm | Daily rainfall in millimetres |
| flow_m3s | Illustrative discharge in cubic metres per second |

Each station is reindexed to its own daily calendar before computing lags. Duplicates, nonfinite measurements and impossible synthetic values are rejected. Missing measurements remain missing: no cross-station or future interpolation and no zero-filling. A missing target or required lag makes a day ineligible for all models.

### Evaluation protocol

Fit each station independently through 31 December 2022, then evaluate fixed coefficients over 2023. At the end of day t, only observations from t and earlier are available to forecast day t+1. The target-day calendar is known. Compare persistence (previous water temperature), seasonal autoregression (previous water temperature and calendar harmonics), and weather-assisted seasonal autoregression (plus previous-day air temperature, rainfall and discharge). Nonnegative clipping reflects the synthetic freshwater temperature convention.

Report MAE and RMSE in degrees Celsius, identical evaluation dates for all three models, station-specific missingness and holdout coverage. This is a one-day-ahead rolling-input experiment, not a year-ahead forecast or evidence of real-world hydrological skill. The simulated weather signal is deliberately constructed; comparative results cannot establish causal influence.

### Observed synthetic run

R 4.5.2, seed 42. The held-out 2023 calendar contained 365 candidate days per station. The quality contract retained 360 for DEMO_A and 358 for DEMO_B (718 of 730 station-days; missing targets/features excluded consistently).

| Station | Model | MAE (°C) | RMSE (°C) |
| --- | --- | ---: | ---: |
| DEMO_A | Persistence | 0.707355 | 0.919133 |
| DEMO_A | Seasonal AR | 0.671904 | 0.859442 |
| DEMO_A | Weather AR | 0.500173 | 0.643550 |
| DEMO_B | Persistence | 0.653579 | 0.816321 |
| DEMO_B | Seasonal AR | 0.622450 | 0.772838 |
| DEMO_B | Weather AR | 0.474512 | 0.597405 |

The weather-assisted model reduced errors on both synthetic stations. The simulation explicitly embeds lagged meteorological inputs, so these observed scores validate the experiment mechanics rather than actual river forecast accuracy. Results were recorded in the [R CI run](https://github.com/Vignesh-Govindaraj1/Swiss-River-Influence/actions/runs/51861277969).

## Historical implementation

- [Cleaning_Weather_Dataset.R](Cleaning_Weather_Dataset.R) and `cleaning.py`: weather filtering and external station-data preparation sketches.
- [Time series for sustainability analytics.R](Time%20series%20for%20sustainability%20analytics.R): historical snow and temperature analysis.
- [Humudity_Precipitation.R](Humudity_Precipitation.R) and `Temp_precip_Final1.R`: exploratory weather forecasting.
- [Water_Temperature.R](Water_Temperature.R) and `weather_3.R`: historical temperature forecasting sketches.

Some historic scripts depend on unavailable local files, pooled station series or full-series interpolation. Their historical results were not reproduced, and exact package versions are not established. Before reusing original data, confirm attribution, source licensing, station identifiers, measurement units and missingness; review historical metadata for sensitivity. Real-data validation should use a documented observation contract and chronological calibration. No original results are replaced.
