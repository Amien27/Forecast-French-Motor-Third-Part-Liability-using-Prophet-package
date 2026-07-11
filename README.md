# P&C Motor Claims Frequency Forecasting

Time-series forecasting and validation analysis of motor insurance claims frequency, built as an actuarial portfolio project demonstrating data preparation, forecasting methodology, and model validation practices relevant to P&C reserving and ratemaking.

## Project Motivation

This project simulates a common actuarial task: forecasting claims frequency trends to support reserving assumptions. It also demonstrates a critical actuarial skill — validating whether a detected pattern (e.g., seasonality) reflects genuine structure or model overfitting, using out-of-sample cross-validation.

## Data

Source: `freMTPL2freq` — a widely used French Motor Third-Party Liability dataset (via the `CASdatasets` R package), containing ~678,000 policy-level records with claim counts, exposure, and vehicle/driver characteristics.

**Important note:** This dataset is cross-sectional (one row per policy) and does not include real calendar dates. For the time-series portion of this project, policy dates were randomly simulated across 2020–2022 to construct a monthly claims frequency series. This is clearly a synthetic time dimension — the goal of this section is to demonstrate the forecasting and validation *workflow*, not to draw real business conclusions about seasonal claims patterns.

## Methodology

1. **Data preparation** (`scripts/01_data_prep.R`): Simulated policy dates, aggregated policy-level records into a monthly time series of claims frequency (claims ÷ exposure)
2. **Forecasting** (`scripts/02_prophet_model.R`): Fit a Prophet model with default yearly seasonality
3. **Validation**: Used Prophet's built-in time-series cross-validation to test whether the detected yearly seasonality reflected real signal or overfitting
4. **Comparison model**: Refit without yearly seasonality and re-validated

## Key Findings

The default model's yearly seasonality component showed an implausibly complex wave pattern given random policy dates:

![Seasonality Components](outputs/seasonality_components.png)

Cross-validation confirmed this was overfitting to noise — the model with seasonality showed poor interval coverage (~0%, vs. the expected 80%) and highly inconsistent error (MAPE ranging 3%–50% across horizons):

![Forecast with seasonality](outputs/forecast_plot.png)

Removing yearly seasonality produced a simpler model with substantially better out-of-sample performance (MAPE mostly under 8%, improved coverage):

![Forecast without seasonality](outputs/forecast_no_seasonality.png)

Full cross-validation metrics are available in [`outputs/cv_results_with_seasonality.csv`](outputs/cv_results_with_seasonality.csv) and [`outputs/cv_results_without_seasonality.csv`](outputs/cv_results_without_seasonality.csv).

**Takeaway:** This exercise demonstrates that a visually compelling "seasonal pattern" is not sufficient evidence of real structure — out-of-sample validation is essential before trusting a forecasting model's assumptions, a principle directly applicable to actuarial trend and reserving analysis.

## Repository Structure
