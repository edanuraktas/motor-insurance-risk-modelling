# Motor Insurance Risk Modelling

### Actuarial Frequency, Severity & Extreme Value Analysis

An end-to-end actuarial modelling project using motor third-party liability insurance data. The project investigates claim frequency, claim severity, extreme losses and capped pure premium estimation.

**Developed in:** R · Actuarial Data Analysis · GLM · Extreme Value Theory

---

## 01 — PROJECT AT A GLANCE

| Item | Value |
|---|---:|
| Frequency records | 678,013 |
| Severity records | 26,639 |
| R analysis scripts | 6 |
| Frequency models compared | 2, plus a baseline |

All modelling scripts use the common train-test split defined in `00_setup.R`. The split is performed at policy level to prevent the same policy from appearing in both training and test sets.

| Dataset | Training records | Test records |
|---|---:|---:|
| Frequency | 542,410 | 135,603 |
| Severity | 21,103 | 5,341 |

No policy overlap was found between the training and test sets.
The severity split totals 26,444 records, which is 195 fewer than the full severity file. This difference equals the number of unmatched severity records identified in the audit below.

## 02 — DATA QUALITY & AUDIT

Data quality was examined before modelling. The audit identified record-level inconsistencies that may affect the interpretation of results.

| Audit finding | Records |
|---|---:|
| Exact duplicate severity rows | 255 |
| Unmatched severity records | 195 |
| Positive-claim policies without severity records | 9,116 |

Records were not automatically deleted simply because they were duplicated or unmatched. The audit results are saved in `outputs/tables/`.

## 03 — MODELLING FRAMEWORK

<details>
<summary><strong>01. Claim Frequency — Poisson vs Negative Binomial</strong></summary>

Two count models were fitted using exposure as an offset and compared with a simple baseline based on portfolio-average claim frequency.

**Model performance**

| Model | Test MAE | Test RMSE | Training AIC |
|---|---:|---:|---:|
| Poisson | 0.09946 | 0.24237 | 228562.8 |
| Negative Binomial | 0.09998 | 0.24244 | 227949.6 |

**Baseline comparison — test-set deviance**

| Model | Test deviance |
|---|---:|
| Baseline | 45,599.21 |
| Poisson GLM | 44,146.02 |
| Negative Binomial GLM | 44,144.62 |

Both GLM models reduced test deviance relative to the baseline. The Poisson model reduced test deviance by approximately 3.2%.

**Portfolio-level calibration**

| Measure | Claims per policy |
|---|---:|
| Negative Binomial — predicted | 0.1017 |
| Observed | 0.1021 |

The predicted frequency is approximately 99.6% of the observed frequency.

Negative Binomial achieved a lower training AIC, while Poisson produced marginally lower test MAE and RMSE. The Negative Binomial model provided a closer portfolio-level frequency estimate.

</details>

<details>
<summary><strong>02. Claim Severity — Gamma GLM</strong></summary>

A Gamma Generalized Linear Model with a log link was used to model claim amounts.

**Model performance**

| Metric | Result |
|---|---:|
| Test MAE | 2,057.67 |
| Test RMSE | 9,291.69 |
| Training AIC | 364,996.65 |

The difference between MAE and RMSE indicates that larger prediction errors have a substantial influence on overall model performance. This is consistent with the presence of high-value claims and motivates the tail analysis below.

**Claim severity distribution**

![Severity distribution](outputs/figures/severity_distribution.png)

**Log-scale severity distribution**

![Log-scale severity distribution](outputs/figures/severity_distribution_log.png)

</details>

<details>
<summary><strong>03. Extreme Value Theory — Generalized Pareto Distribution</strong></summary>

The upper tail was examined using a Generalized Pareto Distribution (GPD). Threshold sensitivity was assessed using four thresholds.

| Threshold | Exceedances | Scale | Shape |
|---:|---:|---:|---:|
| 7,500 | 590 | 5,090.26 | 1.0163 |
| 10,000 | 381 | 8,600.10 | 0.9663 |
| 15,000 | 239 | 13,768.21 | 0.9513 |
| 20,000 | 171 | 20,964.48 | 0.8741 |

At the 10,000 threshold, the estimated shape parameter was 0.9663, with a 95% confidence interval of 0.7715–1.1610.

The estimates vary across thresholds, and the confidence interval includes 1. For a GPD, the theoretical mean is finite only when the shape parameter is below 1. The results therefore do not provide conclusive evidence about the existence of a finite theoretical mean for the fitted unbounded tail.

This uncertainty, together with threshold sensitivity, motivates the use of capped severity estimates in the pure premium analysis.

</details>

<details>
<summary><strong>04. Capped Pure Premium Estimation</strong></summary>

Illustrative capped pure premiums were calculated under two policy limits using the training portfolio frequency and a GPD-based tail estimate.

Pure premium is calculated as:

**Pure Premium = Claim Frequency × Capped Claim Severity**

| Policy limit | Training capped severity | Predicted pure premium |
|---:|---:|---:|
| 50,000 | 1,745.84 | 175.19 |
| 100,000 | 1,851.19 | 185.76 |

The estimates were compared with empirical test portfolio pure premiums.

| Policy limit | Predicted | Test empirical | Difference |
|---:|---:|---:|---:|
| 50,000 | 175.19 | 181.73 | -3.6% |
| 100,000 | 185.76 | 193.55 | -4.0% |

The model slightly underestimates the empirical test-set pure premium at both limits. Possible explanations include tail-model assumptions and differences between the training and test portfolios.

These estimates are exploratory and depend on the modelling assumptions, selected thresholds and policy limits.

</details>

## 04 — HOW TO REPRODUCE

1. Clone the repository.
2. Place `freMTPL2freq.csv` and `freMTPL2sev.csv` in `data/raw/`.
3. Use R version 4.6.1.
4. Run the scripts in the following order:

   `00_setup.R` → `01_audit.R` → `02_frequency.R` → `03_severity.R` → `04_extreme_value.R` → `05_pure_premium.R`

The setup script defines the common train-test split and its random seed. Run it before the remaining scripts to reproduce the same split.

Model outputs are saved in `outputs/tables/`, and figures are saved in `outputs/figures/`.

## 05 — PROJECT STRUCTURE

```text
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
```

## 06 — KEY LIMITATIONS

- The dataset does not represent a current insurance portfolio.
- Severity records do not fully reconcile with reported claim counts.
- Duplicate and unmatched records require careful interpretation.
- The Gamma severity model is affected by the presence of large claims.
- GPD estimates are sensitive to threshold selection and parameter uncertainty.
- The confidence interval for the GPD shape parameter includes 1, so the existence of a finite theoretical mean for the unbounded fitted tail cannot be established conclusively.
- Capped pure premium estimates depend on the selected policy limits and modelling assumptions.
- Monetary units have not been independently verified.
- Results are based on a single train-test split. Cross-validation was not performed.
- Pure premium estimates use the portfolio-level average claim frequency, so policy-level risk factors are not reflected.
  
## 07 — TOOLS & METHODS

R · Generalized Linear Models · Poisson Regression · Negative Binomial Regression · Gamma Regression · Generalized Pareto Distribution · Extreme Value Theory · Actuarial Pricing · Data Quality Analysis

**Data source:** [freMTPL2 dataset mirror on Hugging Face](https://huggingface.co/datasets/mabilton/fremtpl2). The dataset was originally published by Arthur Charpentier to accompany *Computational Actuarial Science with R*. For the original dataset documentation, see the [CASdatasets manual](https://dutangc.perso.math.cnrs.fr/RRepository/pub/web/CASdatasets-manual.pdf).

---

## AUTHOR

**Edanur Aktaş**

Actuarial Sciences Student

Interested in insurance pricing, risk modelling, statistical analysis and financial data science.

[GitHub Profile](https://github.com/edanuraktas) · [Project Repository](https://github.com/edanuraktas/motor-insurance-risk-modelling)
