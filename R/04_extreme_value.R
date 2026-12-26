# ==========================================
# 04 - EXTREME VALUE ANALYSIS
# Motor Insurance Risk Modelling
# ==========================================

library(dplyr)
library(here)
library(ismev)

source(here("R", "00_setup.R"))

# 1. THRESHOLD SENSITIVITY
thresholds <- c(7500, 10000, 15000, 20000)

gpd_sensitivity <- bind_rows(
  lapply(thresholds, function(u) {

    model <- ismev::gpd.fit(
      sev_train$ClaimAmount,
      threshold = u,
      show = FALSE
    )

    sigma <- model$mle[1]
    xi <- model$mle[2]

    sigma_se <- model$se[1]
    xi_se <- model$se[2]

    data.frame(
      Threshold = u,
      Exceedances = model$nexc,
      Sigma = sigma,
      Sigma_SE = sigma_se,
      Xi = xi,
      Xi_SE = xi_se,
      Xi_CI_Lower = xi - 1.96 * xi_se,
      Xi_CI_Upper = xi + 1.96 * xi_se,
      Convergence = model$conv
    )
  })
)

print(gpd_sensitivity)

# 2. SAVE RESULTS
write.csv(
  gpd_sensitivity,
  here("outputs", "tables", "gpd_threshold_sensitivity.csv"),
  row.names = FALSE
)
