# ==========================================
# 05 - PURE PREMIUM ESTIMATION & VALIDATION
# Motor Insurance Risk Modelling
# ==========================================

library(dplyr)
library(here)
library(ismev)

source(here("R", "00_setup.R"))

# 1. PORTFOLIO FREQUENCY
portfolio_frequency <- sum(freq_train$ClaimNb) /
  sum(freq_train$Exposure)

test_frequency <- sum(freq_test$ClaimNb) /
  sum(freq_test$Exposure)

# 2. GPD MODEL
threshold <- 10000

gpd_model <- ismev::gpd.fit(
  sev_train$ClaimAmount,
  threshold = threshold,
  show = FALSE
)

sigma <- gpd_model$mle[1]
xi <- gpd_model$mle[2]
stopifnot(
  sigma > 0,
  is.finite(sigma),
  is.finite(xi),
  any(sev_train$ClaimAmount > threshold)
)

# 3. EMPIRICAL BODY AND TAIL PROBABILITY
body_mean <- mean(
  pmin(sev_train$ClaimAmount, threshold)
)

tail_probability <- mean(
  sev_train$ClaimAmount > threshold
)

# 4. CAPPED GPD EXPECTED EXCESS
gpd_capped_excess <- function(limit, u, sigma, xi) {

  d <- limit - u

  if (d <= 0) {
    return(0)
  }

  if (abs(xi) < 1e-8) {
    return(sigma * (1 - exp(-d / sigma)))
  }

  z <- 1 + xi * d / sigma

  if (z <= 0) {
    stop("Invalid GPD parameter combination.")
  }

  if (abs(xi - 1) < 1e-8) {
    return(sigma * log(z))
  }

  sigma / (1 - xi) *
    (1 - z^((xi - 1) / xi))
}

# 5. PURE PREMIUM AND TEST VALIDATION
limits <- c(50000, 100000)

results <- lapply(limits, function(limit) {

  tail_mean <- tail_probability *
    gpd_capped_excess(
      limit,
      threshold,
      sigma,
      xi
    )

  capped_severity <- body_mean + tail_mean

  test_capped_severity <- mean(
    pmin(sev_test$ClaimAmount, limit)
  )

  predicted_pure_premium <-
    portfolio_frequency * capped_severity

  test_empirical_pure_premium <-
    test_frequency * test_capped_severity

  data.frame(
    Limit = limit,
    Training_Frequency = portfolio_frequency,
    Test_Frequency = test_frequency,
    Training_Capped_Severity = capped_severity,
    Test_Capped_Severity = test_capped_severity,
    Predicted_Pure_Premium = predicted_pure_premium,
    Test_Empirical_Pure_Premium = test_empirical_pure_premium
  )
})

pure_premium_results <- bind_rows(results)

print(pure_premium_results)

# 6. SAVE RESULTS
write.csv(
  pure_premium_results,
  here("outputs", "tables", "pure_premium_results.csv"),
  row.names = FALSE
)
