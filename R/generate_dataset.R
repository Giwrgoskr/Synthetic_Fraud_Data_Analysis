# ============================================================
# FRAUD DETECTION UNDER CLASS IMBALANCE AND CONCEPT DRIFT
#
# Synthetic Dataset Generator - Version 1.1 (Scaled & Raw)
# Expanded European Countries & European Comma Formatting
#
# 500,000 transactions
#  50,000 customers
# 12 months
# 3 Concept Drift periods
#
# Seed: 2026
# ============================================================

library(dplyr)
library(ggplot2)
library(lubridate)
library(data.table)

# Set a fixed seed for reproducibility of results
set.seed(2026)

# Define core simulation parameters (number of transactions and customers)
n_transactions <- 500000
n_customers <- 50000

# Create the output directory for saving generated files
output_dir <- "fraud_dataset"

if (!dir.exists(output_dir)) {
  dir.create(output_dir)
}

# Define the simulation timeframe (1 year)
start_date <- as.POSIXct(
  "2025-01-01 00:00:00",
  tz = "Europe/Athens"
)

end_date <- as.POSIXct(
  "2025-12-31 23:59:59",
  tz = "Europe/Athens"
)


# CUSTOMER PROFILE GENERATION (Expanded European Countries)
# Define countries and their respective customer distribution probabilities
country_levels <- c(
  "Greece",
  "Germany",
  "France",
  "Italy",
  "Spain",
  "UK",
  "Portugal",
  "Netherlands",
  "Belgium",
  "Austria",
  "Ireland",
  "Sweden"
)

country_probs <- c(
  0.40, 0.10, 0.10, 0.10, 0.08, 0.05,
  0.04, 0.04, 0.03, 0.03, 0.02, 0.01
)

# Generate the customer profiles data frame
customers <- data.frame(
  
  # Unique customer identifier
  customer_id = sprintf(
    "C%06d",
    1:n_customers
  ),
  
  # Account age in days
  account_age_days = sample(
    30:3650,
    n_customers,
    replace = TRUE
  ),
  
  # Average transaction amount per customer (using log-normal distribution)
  customer_avg_amount = rlnorm(
    n_customers,
    meanlog = log(75),
    sdlog = 0.65
  ),
  
  # Customer risk profile (Low, Medium, High)
  customer_risk_profile = sample(
    c("Low", "Medium", "High"),
    n_customers,
    replace = TRUE,
    prob = c(0.65, 0.28, 0.07)
  ),
  
  # Customer home country
  home_country = sample(
    country_levels,
    n_customers,
    replace = TRUE,
    prob = country_probs
  ),
  
  # Propensity to make online transactions
  online_propensity = rbeta(
    n_customers,
    shape1 = 3,
    shape2 = 5
  ),
  
  # Activity propensity (transaction frequency)
  activity_propensity = rbeta(
    n_customers,
    shape1 = 2,
    shape2 = 8
  )
  
)


# TRANSACTION-CUSTOMER ASSIGNMENT
# Assign transactions to customers, ensuring every customer has at least one transaction
customer_index <- c(
  1:n_customers,
  sample(
    1:n_customers,
    n_transactions - n_customers,
    replace = TRUE
  )
)

customer_index <- sample(customer_index)

transactions <- data.frame(
  customer_id = customers$customer_id[customer_index],
  customer_index = customer_index
)


# TRANSACTION TIME GENERATION
# Generate timestamps for transactions, accounting for potential transaction bursts

year_seconds <- as.numeric(
  difftime(
    end_date,
    start_date,
    units = "secs"
  )
)

customer_anchor <- runif(
  n_customers,
  min = as.numeric(start_date),
  max = as.numeric(end_date)
)

# Burst flag for transaction surges based on customer activity propensity
burst_flag <- rbinom(
  n_transactions,
  size = 1,
  prob = customers$activity_propensity[customer_index]
)

random_time <- runif(
  n_transactions,
  min = 0,
  max = year_seconds
)

burst_time <- customer_anchor[customer_index] +
  runif(
    n_transactions,
    min = -1800,
    max = 1800
  )

# Calculate transaction seconds (random or within a burst window)
transaction_seconds <- ifelse(
  burst_flag == 1,
  burst_time,
  as.numeric(start_date) + random_time
)

transaction_seconds <- pmin(
  pmax(
    transaction_seconds,
    as.numeric(start_date)
  ),
  as.numeric(end_date)
)

# Convert to POSIXct while maintaining full time precision and timezone
transactions$transaction_time <- as.POSIXct(
  transaction_seconds,
  origin = "1970-01-01",
  tz = "Europe/Athens"
)

# Merge transaction data with customer profiles
transactions <- merge(
  transactions,
  customers,
  by = "customer_id",
  all.x = TRUE,
  sort = FALSE
)

# Sort transactions chronologically
transactions <- transactions %>%
  arrange(transaction_time)


# TEMPORAL PERIOD ASSIGNMENT
# Divide the year into 3 periods to simulate Concept Drift (behavioral/pattern shifts over time)

transactions$month <- month(
  transactions$transaction_time
)

transactions$drift_period <- case_when(
  transactions$month <= 4 ~ "Period_1",
  transactions$month <= 8 ~ "Period_2",
  TRUE ~ "Period_3"
)

transactions$drift_period <- factor(
  transactions$drift_period,
  levels = c(
    "Period_1",
    "Period_2",
    "Period_3"
  )
)

period <- as.character(
  transactions$drift_period
)

n <- nrow(transactions)


# TRANSACTION CHARACTERISTICS
# Define transaction types, amounts, and online/card attributes

transactions$transaction_type <- sample(
  c(
    "Purchase",
    "Transfer",
    "Withdrawal",
    "Payment"
  ),
  n,
  replace = TRUE,
  prob = c(0.55, 0.18, 0.12, 0.15)
)

# Adjust online probability based on the drift period (Concept Drift)
online_probability <-
  transactions$online_propensity +
  ifelse(period == "Period_1", 0.05,
         ifelse(period == "Period_2", 0.02, 0)
  )

online_probability <- pmin(
  pmax(online_probability, 0.02),
  0.95
)

transactions$online_transaction <- rbinom(
  n,
  size = 1,
  prob = online_probability
)

transactions$card_present <- rbinom(
  n,
  size = 1,
  prob = ifelse(
    transactions$online_transaction == 1,
    0.02,
    0.85
  )
)

transaction_type_multiplier <- case_when(
  transactions$transaction_type == "Purchase" ~ 1.0,
  transactions$transaction_type == "Transfer" ~ 2.0,
  transactions$transaction_type == "Withdrawal" ~ 0.8,
  TRUE ~ 1.2
)

period_amount_multiplier <- case_when(
  period == "Period_1" ~ 1.00,
  period == "Period_2" ~ 0.98,
  TRUE ~ 1.02
)

# Calculate transaction amount based on customer average and multipliers
transactions$amount <- rlnorm(
  n,
  meanlog = log(
    transactions$customer_avg_amount *
      transaction_type_multiplier *
      period_amount_multiplier
  ),
  sdlog = 0.55
)

transactions$amount <- round(
  transactions$amount,
  2
)


# CUSTOMER TRANSACTION HISTORY
# Calculate historical rolling features (last hour velocity, 30-day moving average) using data.table

DT <- as.data.table(transactions)

setorder(
  DT,
  customer_id,
  transaction_time
)

# Calculate transactions in the last hour (velocity check)
DT[,
   transactions_last_hour := {
     tt <- as.numeric(transaction_time)
     position <- seq_len(.N)
     previous_position <- findInterval(
       tt - 3600,
       tt
     )
     position - 1L - previous_position
   },
   by = customer_id
]

# Calculate average amount over the last 30 days
DT[,
   avg_amount_30d := {
     tt <- as.numeric(transaction_time)
     amounts <- amount
     cumulative_amount <- c(
       0,
       cumsum(amounts)
     )
     position <- seq_len(.N)
     previous_position <- findInterval(
       tt - 30 * 86400,
       tt
     )
     previous_count <- position - 1L - previous_position
     previous_sum <- cumulative_amount[position] -
       cumulative_amount[previous_position + 1L]
     average_amount <- ifelse(
       previous_count > 0,
       previous_sum / pmax(previous_count, 1),
       customer_avg_amount
     )
     average_amount
   },
   by = customer_id
]

DT[, avg_amount_30d := round(
  avg_amount_30d,
  2
)]

setorder(
  DT,
  transaction_time
)

transactions <- as.data.frame(DT)


# GEOGRAPHICAL CHARACTERISTICS 
# Generate geographical details, distance from home, and device risk metrics

home_index <- match(
  transactions$home_country,
  country_levels
)

foreign_probability <- case_when(
  period == "Period_1" ~ 0.20,
  period == "Period_2" ~ 0.15,
  TRUE ~ 0.10
)

foreign_flag <- rbinom(
  n,
  size = 1,
  prob = foreign_probability
)

n_countries <- length(country_levels)

country_offset <- sample(
  1:(n_countries - 1),
  n,
  replace = TRUE
)

foreign_country_index <- (
  (home_index - 1 + country_offset) %% n_countries
) + 1

transactions$country <- ifelse(
  foreign_flag == 1,
  country_levels[foreign_country_index],
  transactions$home_country
)

is_foreign <- as.integer(
  transactions$country != transactions$home_country
)

transactions$foreign_transaction <- is_foreign

transactions$distance_from_home <- round(
  rexp(
    n,
    rate = 1 / 45
  ),
  2
)

risk_shape <- ifelse(
  transactions$customer_risk_profile == "High",
  4,
  ifelse(
    transactions$customer_risk_profile == "Medium",
    3,
    2
  )
)

transactions$device_risk <- rbeta(
  n,
  shape1 = risk_shape,
  shape2 = 5
)

transactions$device_risk <- pmin(
  pmax(
    transactions$device_risk +
      ifelse(period == "Period_3", -0.04, 0),
    0
  ),
  1
)

transactions$device_risk <- round(
  transactions$device_risk,
  3
)

failed_lambda <- case_when(
  transactions$customer_risk_profile == "Low" ~ 0.15,
  transactions$customer_risk_profile == "Medium" ~ 0.35,
  TRUE ~ 0.65
)

transactions$failed_attempts <- rpois(
  n,
  lambda = failed_lambda
)


# MERCHANT CATEGORY GENERATION
# Assign merchant categories to transactions

transactions$merchant_category <- sample(
  c(
    "Retail",
    "Travel",
    "Electronics",
    "Food",
    "Entertainment",
    "Services"
  ),
  n,
  replace = TRUE,
  prob = c(0.25, 0.10, 0.15, 0.25, 0.10, 0.15)
)


# FRAUD PROBABILITY MODEL
# Calculate fraud probabilities via logit equations across different drift periods
amount_ratio_log <- log(
  transactions$amount /
    pmax(transactions$avg_amount_30d, 1)
)

amount_ratio_log <- pmax(
  pmin(amount_ratio_log, 4),
  -4
)

log_distance <- log1p(
  transactions$distance_from_home
)

velocity <- transactions$transactions_last_hour

failed <- transactions$failed_attempts

device <- transactions$device_risk

online <- transactions$online_transaction

# Fraud model - Period 1
eta_p1 <-
  -5.8 +
  1.10 * amount_ratio_log +
  1.00 * online +
  1.70 * is_foreign +
  0.80 * device +
  0.10 * log_distance

# Fraud model - Period 2
eta_p2 <-
  -5.7 +
  -0.70 * amount_ratio_log +
  0.45 * velocity +
  0.65 * failed +
  0.40 * online +
  0.40 * is_foreign

# Fraud model - Period 3
eta_p3 <-
  -5.2 +
  -0.90 * device +
  -0.12 * log_distance +
  0.40 * velocity +
  0.25 * failed

fraud_logit <- case_when(
  period == "Period_1" ~ eta_p1,
  period == "Period_2" ~ eta_p2,
  TRUE ~ eta_p3
)

# Convert logit to probability using the plogis (sigmoid) function
transactions$fraud_probability <- plogis(
  fraud_logit
)

transactions$fraud_probability <- pmin(
  pmax(
    transactions$fraud_probability,
    0.00001
  ),
  0.20
)

# Generate binary fraud label (0 = Legitimate, 1 = Fraudulent)
transactions$fraud <- rbinom(
  n,
  size = 1,
  prob = transactions$fraud_probability
)


# FRAUD TYPE
# Define specific fraud types based on period and anomaly characteristics
transactions$fraud_type <- "Legitimate"

fraud_indices <- which(
  transactions$fraud == 1
)

transactions$fraud_type[fraud_indices] <- ifelse(
  period[fraud_indices] == "Period_1",
  "Foreign_High_Value",
  ifelse(
    period[fraud_indices] == "Period_2",
    "Card_Testing",
    "Trusted_Device_Fraud"
  )
)


# IDENTIFIERS AND BASE CLEAN DATASET
# Generate final transaction IDs and select columns for the clean dataset
transactions$transaction_id <- sprintf(
  "TX%08d",
  seq_len(nrow(transactions))
)

clean_data <- transactions %>%
  select(
    transaction_id,
    customer_id,
    transaction_time,
    month,
    drift_period,
    amount,
    transaction_type,
    merchant_category,
    country,
    foreign_transaction,
    card_present,
    online_transaction,
    distance_from_home,
    avg_amount_30d,
    transactions_last_hour,
    account_age_days,
    failed_attempts,
    device_risk,
    customer_risk_profile,
    fraud_type,
    fraud
  )

# Ensure transaction_time column remains as POSIXct
clean_data$transaction_time <- as.POSIXct(clean_data$transaction_time, tz = "Europe/Athens")


# FINAL DATASET VALIDATION
# Check data validity and print basic dataset info
cat("Number of transactions:", nrow(clean_data), "\n")
cat("Number of columns:", ncol(clean_data), "\n")

numeric_columns <- names(
  clean_data[
    ,
    sapply(clean_data, is.numeric)
  ]
)

cat("\nNumeric columns:\n")
print(numeric_columns)

decimal_check <- sapply(
  clean_data[numeric_columns],
  function(x) {
    sum(x %% 1 != 0, na.rm = TRUE)
  }
)

cat("\nNumber of decimal values per column:\n")


# FINAL DATASET EXPORT (EUROPEAN NUMBER FORMATTING)
# Format transaction time to text to prevent alterations during export
clean_data$transaction_time <- format(as.POSIXct(clean_data$transaction_time, tz = "Europe/Athens"), "%Y-%m-%d %H:%M:%S")

# Export to European CSV format (using write.csv2)
write.csv2(
  clean_data,
  file = file.path(
    output_dir,
    "fraud_dataset_european.csv"
  ),
  row.names = FALSE,
  na = ""
)


# EXPORT WITH STANDARD CSV FORMAT (OPTIONAL)
# Export to standard CSV format as well
write.csv(
  clean_data,
  file = file.path(
    output_dir,
    "fraud_dataset_standard.csv"
  ),
  row.names = FALSE,
  na = ""
)


# FINAL SUMMARY
# Print completion message and dataset summary statistics
cat("\n====================================\n")
cat("FRAUD DATASET GENERATION COMPLETED\n")
cat("====================================\n")

cat("Transactions:", nrow(clean_data), "\n")
cat("Customers:", length(unique(clean_data$customer_id)), "\n")

cat(
  "Fraud transactions:",
  sum(clean_data$fraud == 1),
  "\n"
)

cat(
  "Fraud percentage:",
  round(mean(clean_data$fraud) * 100, 4),
  "%\n"
)

cat("\nFiles saved in:", output_dir, "\n")
cat("\nEuropean CSV:\n")
cat("fraud_dataset_european.csv\n")
cat("\nStandard CSV:\n")
cat("fraud_dataset_standard.csv\n")
cat("\n====================================\n")