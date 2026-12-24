# Motor Insurance Risk Modelling
# 02_frequency.R

# Analysis code and documented results will be added here.

# ==========================================
# 02 - FREQUENCY MODELLING
# ==========================================

library(dplyr)
library(MASS)
library(here)

# Load data
freq <- readr::read_csv(
  here("data", "raw", "freMTPL2freq.csv"),
  show_col_types = FALSE
)

# Train-test split
set.seed(2026)

train_index <- sample(
  seq_len(nrow(freq)),
  size = floor(0.8 * nrow(freq))
)

freq_train <- freq[train_index, ]
freq_test  <- freq[-train_index, ]

# Poisson model
freq_poisson <- glm(
  ClaimNb ~ VehPower + VehAge + DrivAge +
    BonusMalus + VehBrand + VehGas + Area +
    Density + Region +
    offset(log(Exposure)),
  family = poisson(link = "log"),
  data = freq_train
)

# Negative Binomial model
freq_nb <- MASS::glm.nb(
  ClaimNb ~ VehPower + VehAge + DrivAge +
    BonusMalus + VehBrand + VehGas + Area +
    Density + Region +
    offset(log(Exposure)),
  data = freq_train
)

# Test predictions
pred_poisson <- predict(
  freq_poisson, newdata = freq_test, type = "response"
)

pred_nb <- predict(
  freq_nb, newdata = freq_test, type = "response"
)

# Evaluation
frequency_results <- data.frame(
  Model = c("Poisson", "Negative Binomial"),
  MAE = c(
    mean(abs(freq_test$ClaimNb - pred_poisson)),
    mean(abs(freq_test$ClaimNb - pred_nb))
  ),
  RMSE = c(
    sqrt(mean((freq_test$ClaimNb - pred_poisson)^2)),
    sqrt(mean((freq_test$ClaimNb - pred_nb)^2))
  ),
  AIC = c(AIC(freq_poisson), AIC(freq_nb))
)

print(frequency_results)

write.csv(
  frequency_results,
  here("outputs", "tables", "frequency_model_comparison.csv"),
  row.names = FALSE
)

