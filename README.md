# Willamette River at Portland: Water Quality vs. Oregon Standards

How often does the Willamette River in downtown Portland fail Oregon's water quality standards, and when?

I used 16 years (2010–2025) of daily data from the USGS continuous water-quality monitor at the Morrison Bridge (site 14211720) and compared temperature, pH, and dissolved oxygen with Oregon's Clean Water Act criteria. This is a screening analysis, the same first step used to support 303(d) listings and TMDL work.

![Temperature vs. criterion](fig1_temperature_vs_criterion.png)

## Why it matters

The lower Willamette is a designated migration corridor for threatened Chinook salmon and steelhead. When the water gets too warm, migrating fish are stressed, and warm water also holds less oxygen. The river is already under a temperature TMDL, so knowing *when* and *how often* the criterion is exceeded tells you when management (cold-water refuges, flow releases from upstream dams, shading) has to work hardest.

## Criteria applied

| Parameter | Criterion | Source |
|---|---|---|
| Temperature | 20.0 °C, 7-day average of daily maximum (7DADM) | OAR 340-041-0028, lower Willamette migration corridor |
| pH | 6.5–8.5 | OAR 340-041-0345 |
| Dissolved oxygen | 6.5 mg/L daily mean (screening value) | Compare with OAR 340-041-0016 |

## Key findings

- **The temperature criterion was exceeded every summer from 2010 to 2025**, averaging **78 days per year** (range 48–105).
- **Exceedances have tended to start earlier.** In 2010–2012 the first exceedance came between July 12 and July 30. In most years since 2015 it has come in June (as early as June 6). The seasons with the most days over the criterion were 2025 (105), 2015 (104), and 2021 (95). This is a descriptive pattern over 16 years, not a tested trend.
- **The hottest year was 2015**, with a peak 7DADM of 26.6 °C, 6.6 °C above the criterion.
- **pH was rarely a problem.** It was outside 6.5–8.5 on only 8 days in 16 years (3 in 2015, 5 in 2016).
- **Dissolved oxygen falls about 0.30 mg/L for every 1 °C of warming** (R² = 0.91, n = 5,764 days). This is an association, not causation, though it matches how oxygen solubility drops as water warms.
- **Dissolved oxygen was rarely low.** It fell below the 6.5 mg/L screening value on only 2 days, both in 2014.
- Data coverage was about 99% or higher for every series.

![Exceedance days per year](fig2_exceedance_days.png)

![Dissolved oxygen vs. temperature](fig3_do_vs_temp.png)

## Methods

1. Pulled daily max/min/mean temperature, dissolved oxygen, and pH with the USGS `dataRetrieval` R package (`read_waterdata_daily`).
2. Checked how complete each series was (the monitor has gaps for maintenance and fouling).
3. Calculated the 7DADM for temperature with a trailing 7-day rolling mean.
4. Counted exceedance days per year for each parameter.
5. Fit a simple linear model of dissolved oxygen on water temperature.

## Limitations

- Provisional USGS data can be revised.
- One site only. Conditions vary along the river, and off-channel cold-water refuges aren't captured.
- This is a screen, not a formal DEQ assessment. DEQ applies additional data-sufficiency and listing rules.

## Run it yourself

```r
install.packages(c("dataRetrieval", "dplyr", "tidyr", "ggplot2", "zoo"))
source("analysis.R")
```

The script uses the saved `raw_daily.csv` if it is there and downloads the data from USGS if not. It saves `exceedance_summary.csv` and three figures.

## Data source

U.S. Geological Survey, Willamette River at Portland, OR (14211720), accessed through the USGS Water Data API.
