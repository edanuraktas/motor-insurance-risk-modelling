# ==========================================
# 03 - SEVERITY MODELLING
# Motor Insurance Risk Modelling
# ==========================================

library(dplyr)
library(here)

source(here("R", "00_setup.R"))

stopifnot(
  all(sev_train$ClaimAmount > 0),
  all(sev_test$ClaimAmount > 0)
)

# 1. BASELINE MODEL
baseline_severity <- mean(sev_train$ClaimAmount)

pred_baseline <- rep(
  baseline_severity,
  nrow(sev_test)
)

# 2. GAMMA GLM
severity_gamma <- glm(
  ClaimAmount ~ VehPower + VehAge + DrivAge +
    BonusMalus + VehBrand + VehGas + Area +
    Density + Region,
  family = Gamma(link = "log"),
  data = sev_train
)

# 3. TEST PREDICTIONS
pred_gamma <- predict(
  severity_gamma,
  newdata = sev_test,
  type = "response"
)

# 4. MODEL EVALUATION
predictions <- list(
  Baseline = pred_baseline,
  Gamma = pred_gamma,
  Lognormal = pred_lognormal
)

severity_results <- bind_rows(
  lapply(names(predictions), function(model_name) {

    prediction <- predictions[[model_name]]

    data.frame(
      Model = model_name,
      MAE = mean(abs(sev_test$ClaimAmount - prediction)),
      RMSE = sqrt(mean((sev_test$ClaimAmount - prediction)^2)),
      Actual_Mean = mean(sev_test$ClaimAmount),
      Predicted_Mean = mean(prediction),
      AIC = if (model_name == "Gamma") {
        AIC(severity_gamma)
      } else if (model_name == "Lognormal") {
        AIC(severity_lognormal)
      } else {
        NA_real_
      }
    )
  })
)

print(severity_results)

# 5. SAVE RESULTS
write.csv(
  severity_results,
  here("outputs", "tables", "severity_model_results.csv"),
  row.names = FALSE
)
# ==========================================
# 6. SEVERITY CALIBRATION
# ==========================================

severity_calibration <- data.frame(

  Metric = c(
    "Mean",
    "Median",
    "90th Percentile",
    "95th Percentile",
    "99th Percentile"
  ),

  Actual = c(
    mean(sev_test$ClaimAmount),
    median(sev_test$ClaimAmount),
    quantile(sev_test$ClaimAmount, 0.90),
    quantile(sev_test$ClaimAmount, 0.95),
    quantile(sev_test$ClaimAmount, 0.99)
  ),

  Predicted = c(
    mean(pred_gamma),
    median(pred_gamma),
    quantile(pred_gamma, 0.90),
    quantile(pred_gamma, 0.95),
    quantile(pred_gamma, 0.99)
  )
)

print(severity_calibration)

write.csv(
  severity_calibration,
  here("outputs", "tables", "severity_calibration.csv"),
  row.names = FALSE
)
# 6. GROUPED SEVERITY CALIBRATION

calibration_data <- data.frame(
  Actual = sev_test$ClaimAmount,
  Predicted = pred_gamma
)

calibration_data$Decile <- dplyr::ntile(
  calibration_data$Predicted, 10
)

severity_group_calibration <- calibration_data %>%
  group_by(Decile) %>%
  summarise(
    Claim_Count = n(),
    Actual_Mean = mean(Actual),
    Predicted_Mean = mean(Predicted),
    .groups = "drop"
  )

print(severity_group_calibration)

write.csv(
  severity_group_calibration,
  here("outputs", "tables", "severity_group_calibration.csv"),
  row.names = FALSE
)
# 6. GROUPED SEVERITY CALIBRATION

calibration_data <- data.frame(
  Actual = sev_test$ClaimAmount,
  Predicted = pred_gamma
)

calibration_data$Decile <- dplyr::ntile(
  calibration_data$Predicted, 10
)

severity_group_calibration <- calibration_data %>%
  group_by(Decile) %>%
  summarise(
    Claim_Count = n(),
    Actual_Mean = mean(Actual),
    Predicted_Mean = mean(Predicted),
    .groups = "drop"
  )

print(severity_group_calibration)

write.csv(
  severity_group_calibration,
  here("outputs", "tables", "severity_group_calibration.csv"),
  row.names = FALSE
)
severity_lognormal <- lm(
  log(ClaimAmount) ~ VehPower + VehAge + DrivAge +
    BonusMalus + VehBrand + VehGas + Area +
    Density + Region,
  data = sev_train
)

pred_lognormal <- exp(
  predict(
    severity_lognormal,
    newdata = sev_test
  )
)
