# ============================================================
# FRAUD DETECTION - REALISTIC DIRTY DATA GENERATOR (V1.0)
# Simple and Controlled Data Corruption
#
# 500,000 original transactions
# Small percentage of dirty data
# Missing values, outliers, formatting errors and duplicates
# ============================================================

library(dplyr)

# Set seed for reproducibility of random data corruption
set.seed(2026)

# Copy the original clean dataset to serve as the base for corruption
raw_data <- clean_data

n_rows <- nrow(raw_data)

cat(
  "Starting dirty data generation for",
  n_rows,
  "transactions...\n"
)

# Helper function to randomly select a proportion of indices for corruption
get_indices <- function(n_total, proportion) {
  sample(
    seq_len(n_total),
    size = round(n_total * proportion),
    replace = FALSE
  )
}


# Introduce missing values in device risk (NA)
raw_data$device_risk[
  get_indices(n_rows, 0.015)
] <- NA

# Introduce missing values in 30-day average transaction amount (NA)
raw_data$avg_amount_30d[
  get_indices(n_rows, 0.010)
] <- NA

# Introduce missing values for distance on a subset of online transactions
online_idx <- which(
  raw_data$online_transaction == 1
)

if (length(online_idx) > 0) {
  
  distance_idx <- sample(
    online_idx,
    size = round(length(online_idx) * 0.03)
  )
  
  raw_data$distance_from_home[distance_idx] <- NA
}

# Introduce missing merchant categories (empty strings)
merchant_idx <- get_indices(n_rows, 0.01)

raw_data$merchant_category[merchant_idx] <- ""

# Introduce missing countries (NA)
country_idx <- get_indices(n_rows, 0.005)

raw_data$country[country_idx] <- NA


# Extract numeric amounts for transformation
amounts_num <- raw_data$amount

# Introduce extreme outliers (multiply by 10)
outlier_idx <- get_indices(n_rows, 0.0005)

amounts_num[outlier_idx] <-
  amounts_num[outlier_idx] * 10

# Introduce zero-value amounts
zero_idx <- get_indices(n_rows, 0.0002)

amounts_num[zero_idx] <- 0

# Negative amounts (Disabled)
# neg_idx <- get_indices(n_rows, 0.0001)
# 
# amounts_num[neg_idx] <-
#   -abs(amounts_num[neg_idx])

# Apply European number formatting (periods for thousands, commas for decimals)
amounts_char <- format(
  amounts_num,
  big.mark = ".",
  decimal.mark = ",",
  nsmall = 2,
  scientific = FALSE,
  trim = TRUE
)

# Append " EUR" suffix to a small percentage of amount strings
eur_idx <- get_indices(n_rows, 0.02)

amounts_char[eur_idx] <- paste0(
  amounts_char[eur_idx],
  " EUR"
)

raw_data$amount <- amounts_char


# Parse timestamps from the original clean dataset
timestamps <- as.POSIXct(
  clean_data$transaction_time,
  tz = "Europe/Athens"
)

# Convert all timestamps to character format initially
raw_data$transaction_time <- as.character(
  timestamps
)

# Introduce European date format with time (DD/MM/YYYY HH:MM)
fmt1_idx <- get_indices(n_rows, 0.03)

raw_data$transaction_time[fmt1_idx] <- format(
  timestamps[fmt1_idx],
  "%d/%m/%Y %H:%M"
)

# Introduce a different date format without time (DD-MM-YYYY) for another subset
remaining_indices <- setdiff(
  seq_len(n_rows),
  fmt1_idx
)

fmt2_idx <- sample(
  remaining_indices,
  size = round(n_rows * 0.02)
)

raw_data$transaction_time[fmt2_idx] <- format(
  timestamps[fmt2_idx],
  "%d-%m-%Y"
)


# Introduce country formatting errors
countries <- raw_data$country

valid_c_idx <- which(
  !is.na(countries)
)

# Convert a subset of country names to lowercase
lower_c <- sample(
  valid_c_idx,
  size = round(length(valid_c_idx) * 0.01)
)

countries[lower_c] <- tolower(
  countries[lower_c]
)

# Add accidental leading and trailing spaces
remaining_c <- setdiff(
  valid_c_idx,
  lower_c
)

space_c <- sample(
  remaining_c,
  size = round(length(remaining_c) * 0.01)
)

countries[space_c] <- paste0(
  " ",
  countries[space_c],
  " "
)

# Replace full country names ("Germany") with country abbreviations ("DE")
de_idx <- which(
  countries == "Germany"
)

if (length(de_idx) > 0) {
  
  de_sample <- sample(
    de_idx,
    size = round(length(de_idx) * 0.02)
  )
  
  countries[de_sample] <- "DE"
}

raw_data$country <- countries


# Introduce spelling errors in merchant categories ("Retail" -> "Retial")
merchants <- raw_data$merchant_category

retail_idx <- which(
  merchants == "Retail"
)

if (length(retail_idx) > 0) {
  
  typo_idx <- sample(
    retail_idx,
    size = round(length(retail_idx) * 0.03)
  )
  
  merchants[typo_idx] <- "Retial"
}

raw_data$merchant_category <- merchants


# Introduce logical inconsistencies: 
# online transactions incorrectly recorded as card-present
online_cases <- which(
  raw_data$online_transaction == 1
)

if (length(online_cases) > 0) {
  
  inconsistent_idx <- sample(
    online_cases,
    size = round(length(online_cases) * 0.01)
  )
  
  raw_data$card_present[inconsistent_idx] <- 1
}


# Duplicate 0.3% of the records to simulate data redundancy issues
dup_idx <- get_indices(n_rows, 0.003)

duplicates <- raw_data[dup_idx, ]

# Combine original records with the generated duplicates
final_dirty_data <- bind_rows(
  raw_data,
  duplicates
)

# Shuffle the combined dataset rows randomly
final_dirty_data <- final_dirty_data[
  sample(nrow(final_dirty_data)),
]

rownames(final_dirty_data) <- NULL


# Define output directory and file path
output_dir <- "fraud_dataset"

if (!dir.exists(output_dir)) {
  dir.create(output_dir)
}

output_file <- file.path(
  output_dir,
  "fraud_detection_raw_data.csv"
)

# Export the final dirty dataset using European CSV format (semicolon separator)
write.csv2(
  final_dirty_data,
  file = output_file,
  row.names = FALSE,
  na = "",
  fileEncoding = "UTF-8"
)


# Print final execution summary and metrics
cat("\n====================================\n")
cat("DIRTY DATASET GENERATION COMPLETED\n")
cat("====================================\n")

cat(
  "Original transactions:",
  nrow(clean_data),
  "\n"
)

cat(
  "Final transactions:",
  nrow(final_dirty_data),
  "\n"
)

cat(
  "Additional duplicate records:",
  nrow(final_dirty_data) - nrow(raw_data),
  "\n"
)

cat(
  "Missing device risk:",
  sum(is.na(final_dirty_data$device_risk)),
  "\n"
)

cat(
  "Missing average amount:",
  sum(is.na(final_dirty_data$avg_amount_30d)),
  "\n"
)

cat(
  "Missing distance:",
  sum(is.na(final_dirty_data$distance_from_home)),
  "\n"
)

cat(
  "Missing countries:",
  sum(is.na(final_dirty_data$country)),
  "\n"
)

cat(
  "Empty merchant categories:",
  sum(final_dirty_data$merchant_category == "", na.rm = TRUE),
  "\n"
)

cat(
  "Output file:",
  output_file,
  "\n"
)

cat("\n====================================\n")