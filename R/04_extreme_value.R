# Motor Insurance Risk Modelling
# 04_extreme_value.R

# Analysis code and documented results will be added here.

# ==========================================
# 04 - EXTREME VALUE ANALYSIS
# ==========================================

library(dplyr)
library(here)
library(ismev)

freq <- readr::read_csv(
  here("data", "raw", "freMTPL2freq.csv"),
  show_col_types = FALSE
)

sev <- readr::read_csv(
  here("data", "raw", "freMTPL2sev.csv"),
  show_col_types = FALSE
)

# Match datasets
sev_model_data <- inner_join(sev, freq, by = "IDpol")

# Same policy-level split as severity model
set.seed(2026)
policy_ids <- unique(sev_model_data$IDpol)

train_ids <- sample(
  policy_ids,
  size = floor(0.8 * length(policy_ids))
)

sev_train <- filter(sev_model_data, IDpol %in% train_ids)
sev_test  <- filter(sev_model_data, !IDpol %in% train_ids)

# GPD threshold
threshold <- 10000

gpd_model <- ismev::gpd.fit(
  sev_train$ClaimAmount,
  threshold = threshold,
  show = FALSE
)

# Extract parameters
sigma <- gpd_model$mle[1]
xi <- gpd_model$mle[2]

# Test exceedances
test_excess <- sev_test$ClaimAmount[
  sev_test$ClaimAmount > threshold
]

# Conditional GPD quantiles
probabilities <- c(0.50, 0.90, 0.95, 0.99)

gpd_quantiles <- threshold +
  sigma / xi * ((1 - probabilities)^(-xi) - 1)

gpd_results <- data.frame(
  Threshold = threshold,
  Training_Exceedances = sum(sev_train$ClaimAmount > threshold),
  Test_Exceedances = length(test_excess),
  Scale = sigma,
  Shape = xi,
  Probability = probabilities,
  GPD_Quantile = gpd_quantiles
)

print(gpd_results)

write.csv(
  gpd_results,
  here("outputs", "tables", "gpd_results.csv"),
  row.names = FALSE
)
