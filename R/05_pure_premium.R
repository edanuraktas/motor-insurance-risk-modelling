# Motor Insurance Risk Modelling
# 05_pure_premium.R

# Analysis code and documented results will be added here.

# ==========================================
# 05 - PURE PREMIUM ESTIMATION
# ==========================================

library(dplyr)
library(here)
library(ismev)

# Load data
freq <- readr::read_csv(
  here("data", "raw", "freMTPL2freq.csv"),
  show_col_types = FALSE
)

sev <- readr::read_csv(
  here("data", "raw", "freMTPL2sev.csv"),
  show_col_types = FALSE
)

# Frequency training sample
set.seed(2026)

freq_index <- sample(
  seq_len(nrow(freq)),
  size = floor(0.8 * nrow(freq))
)

freq_train <- freq[freq_index, ]

# Portfolio frequency
portfolio_frequency <- sum(freq_train$ClaimNb) /
  sum(freq_train$Exposure)

# Matched severity data
sev_data <- inner_join(sev, freq, by = "IDpol")

# Policy-level severity split
set.seed(2026)

policy_ids <- unique(sev_data$IDpol)

train_ids <- sample(
  policy_ids,
  size = floor(0.8 * length(policy_ids))
)

sev_train <- filter(sev_data, IDpol %in% train_ids)

# GPD model
threshold <- 10000

gpd_model <- ismev::gpd.fit(
  sev_train$ClaimAmount,
  threshold = threshold,
  show = FALSE
)

sigma <- gpd_model$mle[1]
xi <- gpd_model$mle[2]

# Empirical body and tail probability
body_mean <- mean(pmin(sev_train$ClaimAmount, threshold))
tail_probability <- mean(sev_train$ClaimAmount > threshold)

# Expected capped GPD excess
gpd_capped_excess <- function(limit, u, sigma, xi) {
  d <- limit - u
  
  if (d <= 0) return(0)
  
  z <- 1 + xi * d / sigma
  
  if (abs(xi - 1) < 1e-8) {
    return(sigma * log(z))
  }
  
  sigma / (1 - xi) *
    (1 - z^((xi - 1) / xi))
}

# Calculate capped pure premiums
limits <- c(50000, 100000)

results <- lapply(limits, function(limit) {
  
  tail_mean <- tail_probability *
    gpd_capped_excess(limit, threshold, sigma, xi)
  
  capped_severity <- body_mean + tail_mean
  
  data.frame(
    Limit = limit,
    Portfolio_Frequency = portfolio_frequency,
    Body_Mean = body_mean,
    Tail_Contribution = tail_mean,
    Capped_Severity = capped_severity,
    Pure_Premium = portfolio_frequency * capped_severity
  )
})

pure_premium_results <- bind_rows(results)

print(pure_premium_results)

write.csv(
  pure_premium_results,
  here("outputs", "tables", "pure_premium_results.csv"),
  row.names = FALSE
)
