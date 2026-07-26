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

![Seasonality Components](seasonality_components.png)

Cross-validation confirmed this was overfitting to noise — the model with seasonality showed poor interval coverage (~0%, vs. the expected 80%) and highly inconsistent error (MAPE ranging 3%–50% across horizons):

![Forecast with seasonality](forecast_plot.png)

Removing yearly seasonality produced a simpler model with substantially better out-of-sample performance (MAPE mostly under 8%, improved coverage):

![Forecast without seasonality](forecast_no_seasonality.png)

Full cross-validation metrics are available in [`cv_results_with_seasonality.csv`](cv_results_with_seasonality.csv) and [`cv_results_without_seasonality.csv`](cv_results_without_seasonality.csv).

**Takeaway:** This exercise demonstrates that a visually compelling "seasonal pattern" is not sufficient evidence of real structure — out-of-sample validation is essential before trusting a forecasting model's assumptions, a principle directly applicable to actuarial trend and reserving analysis.

## Repository Structure




## GLM Frequency Model (Ratemaking Analysis)

To complement the time-series exercise, a Poisson/Negative Binomial GLM was fit on the original `freMTPL2freq` policy-level data (100,000-row sample due to compute constraints) to model claims frequency as a function of real policyholder and vehicle characteristics — directly relevant to actuarial ratemaking.

**Predictors:** Vehicle power, vehicle age, driver age, Bonus-Malus score, with exposure as an offset.

![Claim Frequency by Driver Age](claim_freq_by_age.png)

![Claim Frequency by Bonus-Malus](claim_freq_by_bonusmalus.png)

A Poisson GLM showed significant overdispersion (dispersion ≈ 1.96). A Negative Binomial GLM was fit as a correction, yielding a better fit (AIC 32176 vs. 32303, θ = 0.842). Coefficient estimates were consistent and statistically significant across both models:

| Predictor | Effect on Claim Frequency |
|---|---|
| Vehicle Power ↑ | Frequency increases (~2.8% per unit) |
| Vehicle Age ↑ | Frequency decreases (~1.2% per year) |
| Driver Age ↑ | Frequency increases slightly (~0.5% per year) — note: modeled linearly, though true relationship is likely U-shaped |
| Bonus-Malus Score ↑ | Frequency increases (~2.7% per point) — consistent with worse driving history predicting more claims |

Full model outputs: [`glm_nb_summary.txt`](glm_nb_summary.txt), [`glm_model_comparison.csv`](glm_model_comparison.csv)





