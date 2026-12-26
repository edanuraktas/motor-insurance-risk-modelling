
# ==========================================
# 01 - DATA AUDIT
# Motor Insurance Risk Modelling
# ==========================================

library(dplyr)
library(ggplot2)
library(here)
library(readr)

# 1. PROJECT INFORMATION

project_name <- "Motor Insurance Risk Modelling"
print(project_name)

# 2. LOAD RAW DATA

freq <- read_csv(
  here("data", "raw", "freMTPL2freq.csv"),
  show_col_types = FALSE
)

sev <- read_csv(
  here("data", "raw", "freMTPL2sev.csv"),
  show_col_types = FALSE
)

# 3. DATASET DIMENSIONS

cat("Frequency dimensions:", dim(freq), "\n")
cat("Severity dimensions:", dim(sev), "\n")

# 4. MISSING VALUES AND DUPLICATES

cat("Missing values in frequency data:\n")
print(colSums(is.na(freq)))

cat("Missing values in severity data:\n")
print(colSums(is.na(sev)))

cat("Duplicate frequency rows:", sum(duplicated(freq)), "\n")
cat("Duplicate severity rows:", sum(duplicated(sev)), "\n")

cat("Unique frequency policies:", n_distinct(freq$IDpol), "\n")
cat("Unique severity policies:", n_distinct(sev$IDpol), "\n")

# 5. DUPLICATED SEVERITY RECORDS

duplicated_sev <- sev[
  duplicated(sev) |
    duplicated(sev, fromLast = TRUE),
]

cat("Duplicated severity records:\n")
print(head(duplicated_sev, 10))

cat("Unique severity records:", nrow(unique(sev)), "\n")

cat(
  "Claim amount in repeated rows:",
  sum(sev$ClaimAmount[duplicated(sev)]),
  "\n"
)

cat(
  "Records with claim amount 1204:",
  sum(sev$ClaimAmount == 1204),
  "\n"
)

cat(
  "Percentage of records with claim amount 1204:",
  sum(sev$ClaimAmount == 1204) / nrow(sev) * 100,
  "\n"
)

cat(
  "Repeated rows with claim amount 1204:",
  sum(duplicated(sev) & sev$ClaimAmount == 1204),
  "\n"
)

sev %>%
  filter(ClaimAmount == 1204) %>%
  summarise(
    Record_Count = n(),
    Unique_Policies = n_distinct(IDpol),
    Repeated_Policies = sum(duplicated(IDpol))
  ) %>%
  print()

# 6. MATCH FREQUENCY AND SEVERITY DATA

matched_sev <- sev %>%
  inner_join(freq, by = "IDpol")

cat("Severity records:", nrow(sev), "\n")
cat("Matched records:", nrow(matched_sev), "\n")
cat("Unmatched records:", nrow(sev) - nrow(matched_sev), "\n")

cat(
  "Unique matched policies:",
  n_distinct(matched_sev$IDpol),
  "\n"
)

cat(
  "Positive-claim policies:",
  sum(freq$ClaimNb > 0),
  "\n"
)

cat(
  "Positive-claim policies without severity records:",
  sum(freq$ClaimNb > 0 & !freq$IDpol %in% sev$IDpol),
  "\n"
)

# 7. AUDIT SUMMARY

audit_summary <- data.frame(
  Metric = c(
    "Frequency policies",
    "Severity records",
    "Positive-claim policies",
    "Total reported claims",
    "Matched severity records",
    "Unmatched severity records",
    "Policies without severity records",
    "Exact duplicate severity rows"
  ),
  Value = c(
    nrow(freq),
    nrow(sev),
    sum(freq$ClaimNb > 0),
    sum(freq$ClaimNb),
    nrow(matched_sev),
    nrow(sev) - nrow(matched_sev),
    sum(freq$ClaimNb > 0 & !freq$IDpol %in% sev$IDpol),
    sum(duplicated(sev))
  )
)

print(audit_summary)

write.csv(
  audit_summary,
  here("outputs", "tables", "audit_summary.csv"),
  row.names = FALSE
)

# 8. SEVERITY DISTRIBUTION

severity_plot <- ggplot(
  sev,
  aes(x = ClaimAmount)
) +
  geom_histogram(
    bins = 60,
    fill = "steelblue",
    color = "white"
  ) +
  labs(
    title = "Distribution of Claim Amounts",
    x = "Claim Amount",
    y = "Number of Claims"
  ) +
  theme_minimal()

print(severity_plot)

ggsave(
  here("outputs", "figures", "severity_distribution.png"),
  plot = severity_plot,
  width = 10,
  height = 6,
  dpi = 300
)

# 9. SEVERITY DISTRIBUTION - LOG SCALE

severity_log_plot <- ggplot(
  sev,
  aes(x = ClaimAmount)
) +
  geom_histogram(
    bins = 60,
    fill = "darkorange",
    color = "white"
  ) +
  scale_x_log10() +
  labs(
    title = "Claim Amount Distribution (Log Scale)",
    x = "Claim Amount (Log Scale)",
    y = "Number of Claims"
  ) +
  theme_minimal()

print(severity_log_plot)

ggsave(
  here("outputs", "figures", "severity_distribution_log.png"),
  plot = severity_log_plot,
  width = 10,
  height = 6,
  dpi = 300
)