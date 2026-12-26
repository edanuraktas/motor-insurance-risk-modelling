
# ==========================================
# 02 - FREQUENCY MODELLING
# Motor Insurance Risk Modelling
# ==========================================

library(dplyr)
library(MASS)
library(here)

source(here("R", "00_setup.R"))

stopifnot(
  all(freq_train$Exposure > 0),
  all(freq_test$Exposure > 0)
)

# ==========================================
# 1. POISSON MODEL
# ==========================================

freq_poisson <- glm(
  ClaimNb ~ VehPower + VehAge + DrivAge +
    BonusMalus + VehBrand + VehGas + Area +
    Density + Region +
    offset(log(Exposure)),
  family = poisson(link = "log"),
  data = freq_train
)

# ==========================================
# 2. NEGATIVE BINOMIAL MODEL
# ==========================================

freq_nb <- MASS::glm.nb(
  ClaimNb ~ VehPower + VehAge + DrivAge +
    BonusMalus + VehBrand + VehGas + Area +
    Density + Region +
    offset(log(Exposure)),
  data = freq_train
)

# ==========================================
# 3. BASELINE MODEL
# ==========================================

# Training portfolio claim frequency
baseline_rate <- sum(freq_train$ClaimNb) /
  sum(freq_train$Exposure)

# Expected claim count for each test policy
pred_baseline <- baseline_rate * freq_test$Exposure

# ==========================================
# 4. TEST PREDICTIONS
# ==========================================

pred_poisson <- predict(
  freq_poisson,
  newdata = freq_test,
  type = "response"
)

pred_nb <- predict(
  freq_nb,
  newdata = freq_test,
  type = "response"
)

# ==========================================
# 5. POISSON DEVIANCE FUNCTION
# ==========================================

poisson_deviance <- function(actual, predicted) {

  predicted <- pmax(predicted, 1e-10)

  terms <- ifelse(
    actual == 0,
    predicted,
    actual * log(actual / predicted) -
      (actual - predicted)
  )

  2 * sum(terms)
}

# ==========================================
# 6. MODEL EVALUATION
# ==========================================

predictions <- list(
  Baseline = pred_baseline,
  Poisson = pred_poisson,
  Negative_Binomial = pred_nb
)

frequency_results <- bind_rows(
  lapply(names(predictions), function(model_name) {

    prediction <- predictions[[model_name]]

    data.frame(
      Model = model_name,
      MAE = mean(abs(freq_test$ClaimNb - prediction)),
      RMSE = sqrt(mean((freq_test$ClaimNb - prediction)^2)),
      Test_Poisson_Deviance = poisson_deviance(
        freq_test$ClaimNb,
        prediction
      ),
      AIC = if (model_name == "Baseline") {
        NA_real_
      } else if (model_name == "Poisson") {
        AIC(freq_poisson)
      } else {
        AIC(freq_nb)
      }
    )
  })
)

print(frequency_results)

# ==========================================
# 7. SAVE RESULTS
# ==========================================

write.csv(
  frequency_results,
  here("outputs", "tables", "frequency_model_comparison.csv"),
  row.names = FALSE
)
print(frequency_results)
# ==========================================
# 8. PORTFOLIO-LEVEL CALIBRATION
# ==========================================

portfolio_calibration <- bind_rows(
  lapply(names(predictions), function(model_name) {

    prediction <- predictions[[model_name]]

    data.frame(
      Model = model_name,

      Actual_Frequency =
        sum(freq_test$ClaimNb) /
        sum(freq_test$Exposure),

      Predicted_Frequency =
        sum(prediction) /
        sum(freq_test$Exposure),

      Relative_Error =
        (
          sum(prediction) -
            sum(freq_test$ClaimNb)
        ) / sum(freq_test$ClaimNb)
    )
  })
)

print(portfolio_calibration)

write.csv(
  portfolio_calibration,
  here("outputs", "tables", "frequency_calibration.csv"),
  row.names = FALSE
)
