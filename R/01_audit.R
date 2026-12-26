# ==========================================
# 01 - DATA AUDIT
# Motor Insurance Risk Modelling
# ==========================================

# 1. Load required packages

library(dplyr)
library(ggplot2)

# 2. Project information

project_name <- "Motor Insurance Risk Modelling"

print(project_name)
# 3. Load raw data

freq <- readr::read_csv(
  here::here("data", "raw", "freMTPL2freq.csv"),
  show_col_types = FALSE
)

sev <- readr::read_csv(
  here::here("data", "raw", "freMTPL2sev.csv"),
  show_col_types = FALSE
)

# 4. Check dataset dimensions

dim(freq)
dim(sev)
# 5. Data quality checks

# Missing values
colSums(is.na(freq))
colSums(is.na(sev))

# Duplicate rows
sum(duplicated(freq))
sum(duplicated(sev))

# Unique policy IDs
length(unique(freq$IDpol))
length(unique(sev$IDpol))
# 6. Inspect duplicated severity records

duplicated_sev <- sev[
  duplicated(sev) |
    duplicated(sev, fromLast = TRUE),
]

head(duplicated_sev, 10)

# Number of unique severity records
nrow(unique(sev))

# Total claim amount in duplicated records
sum(sev$ClaimAmount[duplicated(sev)])

nrow(unique(sev))

sum(sev$ClaimAmount[duplicated(sev)])

head(sev[duplicated(sev) | duplicated(sev, fromLast = TRUE), ], 10)

sum(sev$ClaimAmount == 1204)

sum(sev$ClaimAmount == 1204) / nrow(sev) * 100

sum(duplicated(sev) & sev$ClaimAmount == 1204)

library(dplyr)

sev %>%
  filter(ClaimAmount == 1204) %>%
  summarise(
    Kayit_Sayisi = n(),
    Benzersiz_Police = n_distinct(IDpol),
    Tekrarli_Police = sum(duplicated(IDpol))
  )
# 7. Match frequency and severity datasets

matched_sev <- sev %>%
  inner_join(freq, by = "IDpol")

# Matching summary
cat("Severity records:", nrow(sev), "\n")
cat("Matched records:", nrow(matched_sev), "\n")
cat("Unmatched records:", nrow(sev) - nrow(matched_sev), "\n")

cat(
  "Unique matched policies:",
  n_distinct(matched_sev$IDpol),
  "\n"
)

sev %>%
  count(IDpol, name = "Hasar_Kaydi") %>%
  count(Hasar_Kaydi, name = "Police_Sayisi") %>%
  arrange(Hasar_Kaydi)

# 7. Match frequency and severity datasets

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
# 8. Create audit summary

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
  here::here("outputs", "tables", "audit_summary.csv"),
  row.names = FALSE
)
# 9. Severity distribution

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
  here::here("outputs", "figures", "severity_distribution.png"),
  plot = severity_plot,
  width = 10,
  height = 6,
  dpi = 300
)
# 10. Severity distribution - log scale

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
  here::here("outputs", "figures", "severity_distribution_log.png"),
  plot = severity_log_plot,
  width = 10,
  height = 6,
  dpi = 300
)
