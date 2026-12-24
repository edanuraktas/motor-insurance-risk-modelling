Motor Insurance Risk Modelling

An actuarial data analysis project exploring claim frequency, claim severity, extreme losses and capped pure premium estimation using motor third-party liability insurance data.

Project Overview

This project examines motor insurance risk through a frequency-severity framework. It focuses not only on model fitting, but also on data quality, record reconciliation, model evaluation and the limitations of the available data.

Objectives

Audit and reconcile frequency and severity datasets.

Model claim frequency using Poisson and Negative Binomial regression.

Estimate claim severity using a Gamma Generalized Linear Model.

Explore extreme claim amounts using the Generalized Pareto Distribution.

Calculate illustrative capped pure premium estimates.

Document data limitations and modelling assumptions.

Dataset

The project uses the freMTPL2 frequency and severity datasets.

Source: freMTPL2 dataset mirror

The data are used for educational and portfolio purposes. Monetary units are reported as provided in the dataset; their currency has not been independently verified.

Methodology

Data audit: Missing values, duplicate records, unmatched policy IDs and claim reconciliation.

Frequency modelling: Poisson and Negative Binomial GLMs with exposure as an offset.

Severity modelling: Gamma GLM with a log link.

Extreme value analysis: Generalized Pareto modelling of claims exceeding 10,000 dataset units.

Pure premium: Exploratory capped severity and pure premium estimates under selected policy limits.

Selected Results

Frequency model comparison

Model

Test MAE

Test RMSE

Training AIC

Poisson

0.09946

0.24237

228562.8

Negative Binomial

0.09998

0.24244

227949.6

The Negative Binomial model has a lower training AIC, while the Poisson model has marginally lower test errors.

Severity model

Model

Test MAE

Test RMSE

Training AIC

Gamma GLM

2075.82

12731.42

365093.4

Extreme value analysis

For a threshold of 10,000 dataset units:

Training exceedances: 384

Test exceedances: 94

Estimated scale parameter: 8,020.50

Estimated shape parameter: 1.0256

The reported quantiles are conditional on exceeding the selected threshold.

Capped pure premium estimates

Policy limit

Capped severity

Pure premium

50,000

1,739.27

174.53

100,000

1,846.69

185.31

These are exploratory estimates based on the selected frequency and severity modelling assumptions. They are not commercial tariff recommendations.

Data Quality Findings

Frequency dataset: 678,013 policy records.

Severity dataset: 26,639 claim records.

Exact duplicate severity rows: 255.

Unmatched severity records: 195.

Positive-claim policies without severity records: 9,116.

Records were not automatically removed solely because they were duplicated or unmatched. These issues are documented as part of the audit process.

Project Structure

motor-insurance-risk-modelling/
├── data/
│   ├── raw/
│   └── processed/
├── R/
│   ├── 01_audit.R
│   ├── 02_frequency.R
│   ├── 03_severity.R
│   ├── 04_extreme_value.R
│   └── 05_pure_premium.R
├── outputs/
│   ├── figures/
│   └── tables/
├── analysis/
├── docs/
└── README.md

Reproducibility

The analysis was developed in R. Scripts are numbered in execution order. Raw data files should be placed in data/raw/ before running the scripts.

Limitations

The dataset is not a representation of a current insurance portfolio.

Unmatched and duplicated records require careful interpretation.

Severity records do not fully reconcile with reported claim counts.

Extreme value estimates are sensitive to threshold selection and parameter uncertainty.

The fitted GPD shape parameter is above 1; therefore, the fitted unbounded distribution does not have a finite theoretical mean.

The capped pure premium estimates depend on the selected limits and modelling assumptions.

Author

Actuarial Sciences student interested in insurance pricing, risk modelling and financial data analysis.