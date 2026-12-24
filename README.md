# MOTOR INSURANCE RISK MODELLING

### Actuarial Frequency, Severity & Extreme Value Analysis

An end-to-end actuarial modelling project using motor third-party liability insurance data. The project investigates claim frequency, claim severity, extreme losses and capped pure premium estimation.

**Developed in R · Actuarial Data Analysis · GLM · Extreme Value Theory**

---

## 01 — PROJECT AT A GLANCE

|  |  |
|:---:|:---:|
| **678,013** | **26,639** |
| Frequency records | Severity records |
| **5** | **2** |
| R analysis scripts | Frequency models compared |

---

## 02 — DATA QUALITY & AUDIT

Data quality was examined before modelling. The audit identified record-level inconsistencies that may affect the interpretation of results.

| Audit finding | Records |
|---|---:|
| Exact duplicate severity rows | 255 |
| Unmatched severity records | 195 |
| Positive-claim policies without severity records | 9,116 |

Records were not automatically deleted simply because they were duplicated or unmatched.

---

## 03 — MODELLING FRAMEWORK

<details>
<summary><strong>01. Claim Frequency — Poisson vs Negative Binomial</strong></summary>

Two count models were fitted using exposure as an offset.

| Model | Test MAE | Test RMSE | Training AIC |
|---|---:|---:|---:|
| Poisson | 0.09946 | 0.24237 | 228562.8 |
| Negative Binomial | 0.09998 | 0.24244 | 227949.6 |

Negative Binomial achieved a lower training AIC, while Poisson produced marginally lower test errors.

</details>

<details>
<summary><strong>02. Claim Severity — Gamma GLM</strong></summary>

A Gamma Generalized Linear Model with a log link was used to model claim amounts.

| Metric | Result |
|---|---:|
| Test MAE | 2,075.82 |
| Test RMSE | 12,731.42 |
| Training AIC | 365,093.4 |

**Claim severity distribution**

![Severity distribution](outputs/figures/severity_distribution.png)

**Log-scale severity distribution**

![Log-scale severity distribution](outputs/figures/severity_distribution_log.png)

</details>

<details>
<summary><strong>03. Extreme Value Theory — Generalized Pareto Distribution</strong></summary>

The upper tail was examined using a Generalized Pareto Distribution (GPD), with a threshold of 10,000 dataset units.

| Parameter | Estimate |
|---|---:|
| Training exceedances | 384 |
| Test exceedances | 94 |
| Scale | 8,020.50 |
| Shape | 1.0256 |

The estimated quantiles are conditional on exceeding the selected threshold.

</details>

<details>
<summary><strong>04. Capped Pure Premium Estimation</strong></summary>

Illustrative capped pure premiums were calculated under two policy limits.

| Policy limit | Capped severity | Pure premium |
|---:|---:|---:|
| 50,000 | 1,739.27 | 174.53 |
| 100,000 | 1,846.69 | 185.31 |

These estimates are exploratory and depend on the modelling assumptions and selected policy limits.

</details>

---

## 04 — PROJECT STRUCTURE

```text
motor-insurance-risk-modelling/
│
├── R/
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
```

---

## 05 — KEY LIMITATIONS

- The dataset does not represent a current insurance portfolio.
- Severity records do not fully reconcile with reported claim counts.
- Duplicate and unmatched records require careful interpretation.
- GPD estimates are sensitive to threshold selection and parameter uncertainty.
- The estimated GPD shape parameter exceeds 1, so the fitted unbounded distribution has no finite theoretical mean.
- Monetary units have not been independently verified.

---

## 06 — TOOLS & METHODS

`R` `GLM` `Poisson Regression` `Negative Binomial` `Gamma Regression` `Generalized Pareto Distribution` `Actuarial Pricing`

**Data source:** [freMTPL2 dataset mirror](https://huggingface.co/datasets/mabilton/fremtpl2)

---

## AUTHOR

**Actuarial Sciences Student**

Interested in insurance pricing, risk modelling, statistical analysis and financial data science.

[GitHub Profile](https://github.com/edanuraktas) · [Project Repository](https://github.com/edanuraktas/motor-insurance-risk-modelling)
