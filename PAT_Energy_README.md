# PAT Energy Intelligence

**An end-to-end electricity consumption, tariff and demand forecasting project using Microsoft Power BI, SQL Server, Python and XGBoost.**

Developed by **PARTHA Analytics and Technology (PAT)**.

## Project overview

Energy companies need to understand not only how much electricity people use, but also when they use it, how tariffs affect estimated costs, and how accurately future demand can be predicted.

In this project, we explore historical half-hourly smart meter readings from the Low Carbon London trial. We turn a large volume of household data into a business intelligence report that helps explain consumption patterns, peak demand, household behaviour, electricity pricing and the potential value of machine learning for demand forecasting.

This is an independent portfolio case study using publicly available historical trial data. It was not commissioned or endorsed by UK Power Networks.

## Key findings at a glance

| Metric | Result |
| --- | ---: |
| Reporting households | 5,561 |
| Accepted smart meter readings | 167,811,461 |
| Total observed electricity consumption | 35.54 GWh |
| Mean complete-day consumption per household | 10.22 kWh |
| Observed household-days | 3,510,403 |
| Household-days containing 48 readings | 98.8% |
| Highest simultaneous observed demand | 5.214 MW |
| Mean observed demand | 1.789 MW |
| Estimated 2013 electricity consumption charges | £2,776,509.27 |
| Estimated time-of-use cost reduction versus same-use flat-rate benchmark | £14.42K (2.7%) |
| XGBoost improvement over weekly baseline (MAE) | 11.9% |

All figures refer to the historical sample and the report's unfiltered view, unless otherwise stated.

## Business questions

- When is electricity demand highest and lowest?
- How does consumption change by season, hour and day of the week?
- How do households on standard and time-of-use tariffs differ?
- How complete are the smart meter records?
- What would the same recorded time-of-use consumption have cost under a flat tariff?
- Can we improve a 24-hour-ahead demand forecast compared with a simple historical baseline?

## Data source

The data comes from the [Low Carbon London SmartMeter Energy Consumption Data in London Households](https://data.london.gov.uk/dataset/smartmeter-energy-consumption-data-in-london-households-vqm0d), published through the London Datastore by UK Power Networks / Greater London Authority.

- **Observation period:** November 2011 to February 2014.
- **Granularity:** half-hourly household electricity readings, measured in kWh.
- **Tariff groups:** Standard Tariff and Time of Use Tariff (TOU).
- **Pricing analysis:** 2013 trial only.
- **Attribution:** dataset published under a Creative Commons Attribution licence as identified in the project documentation.

The household identifiers are pseudonymous. The figures describe the participating households, not every household in London or the entire electricity grid.

## Tools and technologies

| Technology | Purpose |
| --- | --- |
| Python | Data preparation and predictive modelling |
| SQL Server | Structured storage, aggregation and warehouse queries |
| Power BI Desktop | Interactive dashboards and reporting |
| Power Query | Importing SQL tables into the semantic model |
| DAX | Business measures, comparisons and KPI calculations |
| XGBoost | Nonlinear demand forecasting |
| pandas, NumPy and pyodbc | Time-series preparation, numerical calculations and SQL connectivity |

## Data architecture

The project transforms smart meter readings into structured analytical data, then brings the results together in Power BI.

```mermaid
flowchart LR
    A[Low Carbon London smart meter data] --> B[Data preparation and aggregation]
    B --> C[SQL Server energy warehouse]
    C --> D[Daily household fact]
    C --> E[Half-hour demand fact]
    C --> F[Date, time, household and tariff dimensions]
    E --> G[Python XGBoost backtest]
    G --> H[SQL daily forecast results]
    D --> I[Power BI semantic model]
    E --> I
    F --> I
    H --> I
    I --> J[Five report pages]
```

### Data model

| Table | Role |
| --- | --- |
| `FactDailyHousehold` | Household-level daily energy, reading counts, peak load and estimated cost |
| `FactHalfHourDemand` | Half-hour energy, reporting household counts, concurrent demand and tariff-band analysis |
| `DimHousehold` | Pseudonymous household identifiers |
| `DimDate` | Calendar attributes and chronological month labels |
| `DimTime` | Time-of-day attributes |
| `DimTariffPlan` | Standard and time-of-use cohorts |
| `DimTariffBand` | Scheduled price-band categories |
| `FactDemandForecast` | Daily forecast metrics and error totals imported from `dbo.PAT_DemandForecastDaily` |

The daily fact is used for overall energy and household-level measures. The interval fact is used for demand and price-band analysis. We do not add energy totals from both facts together, because that would count the same consumption twice. The forecast table is deliberately kept separate from household and tariff filters because the model predicts both cohorts together.

### How we calculate the metrics

- **Energy:** kWh measures the electricity used. We divide kWh by 1,000 for MWh and by 1,000,000 for GWh.
- **Demand:** half-hour energy multiplied by two gives the mean power in kW for that interval; 1,000 kW equals 1 MW.
- **Normalised load:** total interval kWh divided by the number of reporting household readings. This makes comparisons more meaningful when participation changes.
- **Mean complete-day consumption:** first average each household's days with exactly 48 readings, then average across households.
- **Data completeness:** household-days with exactly 48 readings divided by all observed household-days.
- **Effective unit cost:** estimated fully priced energy charges divided by fully priced energy, expressed in pence per kWh.

---

## Power BI report

### Page 1 — Executive Overview

![Figure 1: Executive Overview dashboard](figures/01-executive-overview.png)

*Figure 1. Overall consumption, reporting population, peak demand, tariff participation and estimated costs.*

This page gives decision-makers a quick understanding of the size of the dataset and the main outcomes.

#### What the visuals show

| Visual | Explanation |
| --- | --- |
| Six KPI cards | Total energy, reporting households, smart meter readings, peak demand, mean household daily consumption and 2013 estimated charges. |
| Monthly electricity consumption | Shows how much energy the trial households consumed in each reporting month. |
| Households by tariff plan | Shows the proportion of households in the standard and time-of-use groups. |
| Seasonal consumption per household half-hour | Compares typical half-hour electricity usage across autumn, spring, summer and winter. |
| Peak observed monthly demand | Tracks the highest simultaneous demand recorded in each month. |

The month and tariff slicers allow the reader to explore selected periods and groups.

#### Our findings

- We analysed **35,539,823.31 kWh (35.54 GWh)** of electricity usage from **5,561 households** and **167.81 million readings**.
- Approximately **79.81%** of households were on the standard tariff and **20.19%** on the time-of-use tariff.
- Winter has the highest normalised consumption, while summer has the lowest.
- Monthly totals and peak demand rise toward the winter of 2012–2013, fall through summer 2013 and rise again toward the next winter.
- The observed maximum simultaneous demand was **5.214 MW**; the project reference data identifies it as 20 January 2013 at 18:30.

Monthly totals are affected by how many households were reporting at the time. A rise in total consumption does not necessarily mean that individual households started using more electricity.

### Page 2 — Consumption and Demand

![Figure 2: Consumption and Demand dashboard](figures/02-consumption-and-demand.png)

*Figure 2. Hourly, seasonal, monthly and weekday electricity load patterns.*

This page explains when people consume electricity and when the participating households place the greatest demand on the electricity supply.

#### What the visuals show

| Visual | Explanation |
| --- | --- |
| Four KPI cards | Peak demand, mean observed demand, average number of reporting households per interval and average kWh per household half-hour. |
| Hourly household-normalised load | Compares the typical hourly usage profiles of both tariff groups. |
| Seasonal mean load | Compares half-hour usage by season, taking reporting household counts into account. |
| Average observed demand by month | Shows the mean concurrent demand in MW for each month. |
| Weekday load | Compares normalised consumption across the days of the week. |

The month and tariff slicers help identify periods or cohorts with a different demand profile.

#### Our findings

- Mean observed demand is **1.789 MW**, compared with a peak of **5.214 MW**. The peak is roughly 2.9 times the overall mean.
- An average of **4,224 households** are reporting at a given observed interval.
- Average normalised consumption is **0.2118 kWh per reporting household half-hour**.
- Usage is lowest in the early morning, rises as people start their day, and reaches its strongest typical peak around **18:00–20:00**. Both tariff cohorts follow this general shape.
- Typical load is highest in winter and lowest in summer.
- Weekdays look relatively similar, with Sunday showing the highest average half-hour usage in the report.
- The time-of-use group generally has lower normalised load than the standard group. The report does not establish that the tariff caused this difference.

**Why it matters:** Understanding peak hours and seasonal patterns can help energy teams plan capacity, design demand-management programmes and identify periods worth further investigation.

### Page 3 — Household Intelligence

![Figure 3: Household Intelligence dashboard](figures/03-household-intelligence.png)

*Figure 3. Household-level electricity consumption and data coverage.*

This page moves from overall electricity demand to the usage of individual households and tariff groups.

#### What the visuals show

| Visual | Explanation |
| --- | --- |
| Four KPI cards | Household count, average complete-day usage, number of household-days and share of days with 48 readings. |
| Mean household daily usage by tariff | Compares typical daily electricity consumption between the two cohorts. |
| Monthly complete-day consumption | Shows how household daily usage changes across months for each tariff group. |
| Household-level detail table | Provides pseudonymous household-level total energy, typical daily consumption, number of days, completeness and peak observed kW. |

The month, tariff and household identifier filters allow more detailed analysis without using personal names.

#### Our findings

- The dataset contains **3,510,403 observed household-days**.
- **98.8%** of those household-days contain exactly 48 readings. This is a strong level of completeness under the report's analytical rule.
- Mean complete-day consumption is **10.22 kWh per household**.
- Standard-tariff households have a higher overall average daily consumption than time-of-use households in this sample.
- Both groups show a recurring winter rise and summer decline in daily consumption. Their monthly consumption profiles are broadly similar.
- There is noticeable variation between individual households, showing why a single overall average does not capture every household's energy needs.

**Why it matters:** Household-level analysis can support segmentation, customer engagement and more targeted energy-efficiency advice. The completeness indicator also helps analysts judge when daily metrics are reliable.

### Page 4 — Tariff and Cost Intelligence

![Figure 4: Tariff and Cost Intelligence dashboard](figures/04-tariff-and-cost.png)

*Figure 4. Historical 2013 electricity pricing, usage by price band and same-use cost comparison.*

This page explores the financial side of the trial by comparing estimated electricity charges under the standard and time-of-use pricing schedules. Charges exclude standing charges and are not final customer bills.

#### Historical pricing used in the analysis

| Tariff / price band | Historical rate |
| --- | ---: |
| Standard flat tariff | 14.228p/kWh |
| TOU Low | 3.99p/kWh |
| TOU Normal | 11.76p/kWh |
| TOU High | 67.20p/kWh |

#### What the visuals show

| Visual | Explanation |
| --- | --- |
| Four KPI cards | Total estimated charges, effective unit cost, TOU cost difference against a same-use flat-rate benchmark and percentage difference. |
| Mean consumption by scheduled price band | Compares normalised half-hour usage for both cohorts during the low, normal and high price bands. |
| Effective unit cost by tariff | Shows the average cost per fully priced kWh for each cohort. |
| Energy consumption by scheduled price band | Shows total MWh recorded in each of the price bands. |
| 2013 pricing comparison | Summarises each cohort's estimated charge and effective price per kWh. |

The tariff slicer allows the reader to compare cohorts together or separately.

#### Our findings

| 2013 tariff group | Estimated charge | Effective cost |
| --- | ---: | ---: |
| Standard Tariff | £2,262,350.81 | 14.228p/kWh |
| Time of Use Tariff | £514,158.45 | 13.840p/kWh |
| **Total / combined** | **£2,776,509.27** | **14.154p/kWh** |

*Individual displayed charges are rounded separately; the total is taken from the underlying report.*

- The TOU group's effective cost is **13.840p/kWh**, lower than the standard rate of **14.228p/kWh**.
- Applying the standard rate to the same fully priced energy recorded by the TOU cohort gives an estimated charge approximately **£14,420 higher** than the TOU estimate.
- This represents a **2.7% lower estimated consumption charge** relative to the same-use flat-rate benchmark.
- The normal scheduled price band accounts for most of the recorded 2013 energy volume in both cohorts.
- The TOU cohort has lower average usage than the standard cohort during the high, normal and low scheduled bands, with a more visible gap in the high band.

**Why it matters:** This illustrates how electricity prices and the timing of consumption can influence estimated charges. The same-use comparison isolates the pricing arithmetic for the recorded TOU energy. It does not prove that people changed their behaviour because of the tariff, or that every household would save money by switching.

### Page 5 — Predictive Intelligence

![Figure 5: Predictive Intelligence dashboard](figures/05-predictive-intelligence.png)

*Figure 5. Historical 24-hour-ahead demand forecasting using XGBoost and a weekly baseline.*

This page demonstrates how machine learning can be combined with BI reporting. We predict half-hour electricity demand per reporting household and compare those predictions with actual historical observations.

#### Forecast approach

- **Model:** XGBoost regressor using fixed parameters.
- **Benchmark:** weekly seasonal-naïve forecast — the observed value at the same half-hour seven days earlier.
- **Target:** combined-cohort average demand per reporting household (kW), calculated as twice the interval kWh divided by the number of reporting households.
- **Inputs:** cyclical hour-of-day, weekday and annual calendar features; historical consumption lags; rolling averages and standard deviations.
- **Data quality:** intervals with fewer than 1,000 reporting households, missing observations or invalid energy values are excluded. Gaps are not interpolated.
- **Evaluation:** rolling-origin historical backtest with fixed fitted model, exactly 24 hours ahead. Training observations start in 2013 and finish before the first test forecast origin. All lag and rolling inputs use observations known at least 24 hours earlier.
- **Test window:** 31 January–27 February 2014; 28 complete evaluated days, or **1,344 half-hour predictions**. Both models are assessed on the same eligible slots.

This is not a single forecast of the entire 28-day period generated on the first day. Each prediction has a 24-hour lead and uses the history available at its forecast origin.

#### What the visuals show

| Visual | Explanation |
| --- | --- |
| Five KPI cards | XGBoost MAE, weekly baseline MAE, XGBoost RMSE, relative MAE improvement and evaluated days. |
| Daily mean demand | Compares actual, XGBoost and weekly baseline daily averages. |
| Daily peak demand | Compares actual and predicted maxima of household-normalised half-hour load on each day. |
| Daily half-hour MAE | Shows the average absolute half-hour error for each day and compares the two forecasting approaches. |

#### Forecast results

| Evaluation metric | Result |
| --- | ---: |
| XGBoost MAE | 0.0207 kW/household |
| Weekly baseline MAE | 0.0235 kW/household |
| XGBoost RMSE | 0.0278 kW/household |
| Relative MAE improvement | **11.9%** |
| Evaluated days | 28 |
| Evaluated half-hour slots | 1,344 |

MAE (mean absolute error) measures the average size of a prediction error. RMSE (root mean squared error) places more weight on larger errors. Lower values are better.

Relative MAE improvement is calculated as `(baseline MAE - model MAE) / baseline MAE × 100`. The report rounds its displayed values.

#### Our findings

- XGBoost achieved an **11.9% reduction in mean absolute error** compared with repeating the previous week's demand profile.
- The model generally follows the movement of actual daily mean demand, including several rises and declines across the evaluation window.
- The model is not consistently better on every day and can overestimate some daily peaks, particularly in the later part of the test window.
- The evaluation demonstrates a measurable improvement on this historical sample, but does not establish performance on future seasons or other electricity networks.

**Why it matters:** Better short-term demand forecasts could support planning and operational decisions. A production forecasting system would require broader testing, fresh data, monitoring, weather inputs where useful, and prediction uncertainty estimates.

---

## Main conclusions

Our analysis highlights five practical points:

1. **Demand has a clear daily pattern.** Evening peaks and early-morning lows appear in both tariff groups.
2. **Seasonality is important.** Winter consumption is higher than summer consumption, suggesting the need to account for seasonal effects in planning.
3. **Households behave differently.** The overall mean is useful, but household-level variation matters for more targeted analysis.
4. **Historical pricing can influence estimated charges.** The TOU schedule produced a lower calculated charge for its recorded consumption than a flat-rate benchmark, by approximately £14.42K (2.7%).
5. **Machine learning adds predictive value in this evaluation.** The XGBoost model reduced MAE by 11.9% compared with a weekly baseline over 28 evaluated days.

## Business value

This project demonstrates how energy providers and analysts could use data to support:

- Demand and capacity planning.
- Monitoring of peak periods and consumption trends.
- Household segmentation and usage analysis.
- Transparent tariff benchmarking and cost analysis.
- Data completeness monitoring.
- Short-term forecasting and model comparison.

## Reproducing the Power BI project

The Power BI v2 source package contains the following main components:

```text
PAT Energy.pbip
PAT Energy.Report/
PAT Energy.SemanticModel/
PAT_Energy_Theme.json
forecasting/
    train_forecast.py
    test_forecast.py
    requirements.txt
README.md
figures/                     # The five report images included with this README
```

Prerequisites: Power BI Desktop on Windows, Python, a compatible SQL Server and ODBC driver, and the existing populated energy warehouse. The report source package does not include raw meter data or a database backup.

1. Obtain the source dataset from the London Datastore and prepare the energy warehouse (`PAT_EnergyDW`) with the expected SQL tables.
2. Keep the PBIP report and semantic model folders together.
3. From the project directory and an active Python virtual environment, install the forecasting dependencies and run the backtest:

   ```powershell
   python -m pip install -r forecasting/requirements.txt
   python forecasting/train_forecast.py --server YOUR_SQL_SERVER --database PAT_EnergyDW
   ```

4. The script creates or refreshes the daily forecast SQL table and saves model outputs, interval predictions, daily forecast data and metrics in `forecasting/output/`. It does not alter the existing warehouse facts or dimensions.
5. Open `PAT Energy.pbip` in Power BI Desktop, set the SQL server and database parameters for your own environment, and refresh all data.
6. Review all five report pages.

The forecast tests exercise time-based holdout and handling of missing/invalid timestamps on example data. They are not a replacement for validating real forecast accuracy.

## Important limitations

- The data concerns a historical trial from 2011–2014, not live UK electricity demand.
- The reporting population changes through time, which affects absolute energy and demand totals. Normalisation helps but cannot eliminate changes in cohort composition.
- A 48-reading household-day is a practical completeness rule, not a guarantee of measurement accuracy.
- Tariff cohorts may differ in household characteristics and behaviour. The descriptive comparison does not establish causal savings.
- The 2013 price schedule is historical; estimated charges exclude standing charges and are not present-day energy bills.
- The forecasting model has no weather inputs or uncertainty intervals. Its performance is measured on one 28-day historical holdout; it is not a prediction for the whole electricity network.
- The included images are static exports. Use the Power BI project for interactive filters and scrolling visuals.

## About PARTHA Analytics and Technology

At PARTHA Analytics and Technology, we aim to help organisations create business value from data. We focus on business intelligence, Power BI reporting, data analytics and professional training.

**Founder:** Debodip Chowdhury — Microsoft Certified Power BI Data Analyst Associate (PL-300) and Fabric Analytics Engineer Associate (DP-600).

- [PAT website](https://parthanalytics.co.uk/)
- [PAT YouTube channel](https://www.youtube.com/@PARTHANALYTICS)
- [PAT LinkedIn company page](https://www.linkedin.com/company/partha-analytics-technology/)
- [Debodip Chowdhury on LinkedIn](https://www.linkedin.com/in/debodipchowdhury/)
- [GitHub portfolio](https://github.com/debodip-cloud)

We welcome opportunities to collaborate with businesses and support learners interested in Power BI and data analytics.

## Acknowledgements

Thank you to UK Power Networks and the Greater London Authority for making the historical smart meter dataset available through the London Datastore. This project is independent and is presented for demonstration and educational purposes.
