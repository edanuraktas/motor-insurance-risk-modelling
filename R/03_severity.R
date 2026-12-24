# Motor Insurance Risk Modelling
# 03_severity.R

# Analysis code and documented results will be added here.

# ==========================================
# 03 - SEVERITY MODELLING
# ==========================================

library(dplyr)
library(here)

freq <- readr::read_csv(
  here("data", "raw", "freMTPL2freq.csv"),
  show_col_types = FALSE
)

sev <- readr::read_csv(
  here("data", "raw", "freMTPL2sev.csv"),
  show_col_types = FALSE
)

# Match severity and frequency data
sev_model_data <- inner_join(sev, freq, by = "IDpol")

# Policy-level train-test split
set.seed(2026)

policy_ids <- unique(sev_model_data$IDpol)

train_ids <- sample(
  policy_ids,
  size = floor(0.8 * length(policy_ids))
)

sev_train <- filter(sev_model_data, IDpol %in% train_ids)
sev_test  <- filter(sev_model_data, !IDpol %in% train_ids)

# Gamma model
severity_gamma <- glm(
  ClaimAmount ~ VehPower + VehAge + DrivAge +
    BonusMalus + VehBrand + VehGas + Area +
    Density + Region,
  family = Gamma(link = "log"),
  data = sev_train
)

# Test predictions
pred_gamma <- predict(
  severity_gamma,
  newdata = sev_test,
  type = "response"
)

# Evaluation
severity_results <- data.frame(
  Model = "Gamma",
  MAE = mean(abs(sev_test$ClaimAmount - pred_gamma)),
  RMSE = sqrt(mean((sev_test$ClaimAmount - pred_gamma)^2)),
  Actual_Mean = mean(sev_test$ClaimAmount),
  Predicted_Mean = mean(pred_gamma),
  AIC = AIC(severity_gamma)
)

print(severity_results)

write.csv(
  severity_results,
  here("outputs", "tables", "severity_model_results.csv"),
  row.names = FALSE
)
