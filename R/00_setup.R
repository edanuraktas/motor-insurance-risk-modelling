
# ==========================================
# 00 - COMMON DATA SETUP AND TRAIN-TEST SPLIT
# Motor Insurance Risk Modelling
# ==========================================

library(dplyr)
library(here)
library(readr)

# Load datasets
freq <- read_csv(
  here("data", "raw", "freMTPL2freq.csv"),
  show_col_types = FALSE
)

sev <- read_csv(
  here("data", "raw", "freMTPL2sev.csv"),
  show_col_types = FALSE
)

# Create one common policy-level split
set.seed(2026)

policy_ids <- sort(unique(freq$IDpol))

train_ids <- sample(
  policy_ids,
  size = floor(0.8 * length(policy_ids))
)

test_ids <- setdiff(policy_ids, train_ids)

# Split frequency data
freq_train <- filter(freq, IDpol %in% train_ids)
freq_test  <- filter(freq, IDpol %in% test_ids)

# Match severity records
sev_data <- inner_join(sev, freq, by = "IDpol")

# Split severity data using the same policy IDs
sev_train <- filter(sev_data, IDpol %in% train_ids)
sev_test  <- filter(sev_data, IDpol %in% test_ids)

# Report split information
cat("Frequency training policies:", nrow(freq_train), "\n")
cat("Frequency testing policies:", nrow(freq_test), "\n")

cat("Severity training records:", nrow(sev_train), "\n")
cat("Severity testing records:", nrow(sev_test), "\n")

cat(
  "Policy overlap:",
  length(intersect(
    unique(sev_train$IDpol),
    unique(sev_test$IDpol)
  )),
  "\n"
)
