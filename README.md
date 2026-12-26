MOTOR INSURANCE RISK MODELLING

Actuarial Frequency, Severity & Extreme Value Analysis

An end-to-end actuarial modelling project using motor third-party liability insurance data. The project investigates claim frequency, claim severity, extreme losses and capped pure premium estimation.

Developed in R · Actuarial Data Analysis · GLM · Extreme Value Theory

01 — PROJECT AT A GLANCE





678,013

26,639

Frequency records

Severity records

5

2

R analysis scripts

Frequency models compared

02 — DATA QUALITY & AUDIT

Data quality was examined before modelling. The audit identified record-level inconsistencies that may affect the interpretation of results.

Audit finding

Records

Exact duplicate severity rows

255

Unmatched severity records

195

Positive-claim policies without severity records

9,116

Records were not automatically deleted simply because they were duplicated or unmatched.

03 — MODELLING FRAMEWORK

<details>
<summary><strong>01. Claim Frequency — Poisson vs Negative Binomial</strong></summary>

Two count models were fitted using exposure as an offset.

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

Negative Binomial achieved a lower training AIC, while Poisson produced marginally lower test errors. The Negative Binomial model also provided a closer portfolio-level frequency estimate.

</details>

<details>
<summary><strong>02. Claim Severity — Gamma GLM</strong></summary>

A Gamma Generalized Linear Model with a log link was used to model claim amounts.

Metric

Result

Test MAE

2,057.67

Test RMSE

9,291.69

Training AIC

364,996.65



Claim severity distribution

![Severity distribution](outputs/figures/severity_distribution.png)

Log-scale severity distribution


![Log-scale severity distribution](outputs/figures/severity_distribution_log.png)

</details>

<details>
<summary><strong>03. Extreme Value Theory — Generalized Pareto Distribution</strong></summary>

The upper tail was examined using a Generalized Pareto Distribution (GPD). Threshold sensitivity was assessed using four thresholds.

Threshold

Exceedances

Scale

Shape

7,500

590

5,090.26

1.0163

10,000

381

8,600.10

0.9663

15,000

239

13,768.21

0.9513

20,000

171

20,964.48

0.8741

At the 10,000 threshold, the estimated shape parameter was 0.9663, with a 95% confidence interval of 0.7715–1.1610.

The confidence intervals include 1, and parameter estimates vary across thresholds. These findings indicate uncertainty in the tail behaviour and sensitivity to threshold selection.

</details>

<details>
<summary><strong>04. Capped Pure Premium Estimation</strong></summary>

Illustrative capped pure premiums were calculated under two policy limits using the training portfolio frequency and a GPD-based tail estimate.

Policy limit

Training capped severity

Predicted pure premium

50,000

1,745.84

175.19

100,000

1,851.19

185.76

The estimates were compared with empirical test portfolio pure premiums:

Policy limit

Predicted pure premium

Test empirical pure premium

50,000

175.19

181.73

100,000

185.76

193.55

These estimates are exploratory and depend on the modelling assumptions, selected thresholds and policy limits.

</details>

04 — PROJECT STRUCTURE

motor-insurance-risk-modelling/
│
├── R/
│   ├── 00_setup.R
│   ├── 01_audit.R
│   ├── 02_frequency.R
│   ├── 03_severity.R
│   ├── 04_extreme_value.R
│   └── 05_pure_premium.R
│
├── data/
│   └── raw/
│
├── outputs/
│   ├── figures/
│   └── tables/
│
└── README.md

05 — KEY LIMITATIONS

The dataset does not represent a current insurance portfolio.

Severity records do not fully reconcile with reported claim counts.

Duplicate and unmatched records require careful interpretation.

GPD estimates are sensitive to threshold selection and parameter uncertainty.

The estimated GPD shape parameter and its confidence interval indicate uncertainty about whether the unbounded fitted distribution has a finite theoretical mean.

Monetary units have not been independently verified.

06 — TOOLS & METHODS

R GLM Poisson Regression Negative Binomial Gamma Regression Generalized Pareto Distribution Actuarial Pricing

Data source: freMTPL2 dataset mirror

AUTHOR

Actuarial Sciences Student

Interested in insurance pricing, risk modelling, statistical analysis and financial data science.

GitHub Profile · Project Repository