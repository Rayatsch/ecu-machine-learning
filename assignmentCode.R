# ===========================================================================
# R Script for Data Exploration and Cleaning (Assignment 1 - WACY-COM)
# ===========================================================================
# Student name: Abdul Syarif bin Abdul Halim
# S.Number: 10677158
# Date: 15/03/2025
# Description: This script performs exploratory data analysis (EDA) and
# data cleaning on the WACY-COM dataset to identify patterns in cyber-attacks.
# ===========================================================================

install.packages("tidyverse")
install.packages("moments")
# Load Required Libraries
library(tidyverse)  # Includes dplyr (data manipulation)
library(moments)    # Required for skewness calculation


# ===========================================================================
# 1. Load & Prepare the Data
# ===========================================================================


# Load dataset
dat <- read.csv("WACY-COM.csv", na.strings=NA, stringsAsFactors=TRUE)

# Set seed for reproducibility (Replace with your Student ID)
set.seed(10677158)  # Change this to your actual student ID

# Select a random sample of 400 rows
selected.rows <- sample(1:nrow(dat), size=400, replace=FALSE)

# Create the sub-sample dataset
mydata <- dat[selected.rows, ]

# Check dimensions (should be 400 rows)
dim(mydata)

# Define categorical variables
categorical_vars <- c("Port", "Protocol", "Target.Honeypot.Server.OS",
                      "Source.OS.Detected", "Source.Port.Range",
                      "Source.IP.Type.Detected", "APT")

# Define numeric variables explicitly
numeric_columns <- c("Hits", "Average.Request.Size.Bytes", "Attack.Window.Seconds",
                     "Average.Attacker.Payload.Entropy.Bits",
                     "Attack.Source.IP.Address.Count",
                     "Average.ping.to.attacking.IP.milliseconds",
                     "Average.ping.variability",
                     "Individual.URLs.requested", "IP.Range.Trust.Score")

# ===========================================================================
# 2. Exploratory Data Analysis (EDA)
# ===========================================================================

# (i) Analyzing Categorical and Binary Variables
# ----------------------------------------------
# Function to summarize categorical variables (Counts & Percentages)


# Print header for categorical summary
cat("\n", "===================================", "\n")
cat("          CATEGORICAL SUMMARY          ", "\n")
cat(      "===================================", "\n")


# Create an empty data frame to store categorical summaries
categorical_summary_df <- data.frame(Categorical = character(),
                                     Category = character(),
                                     `N (%)` = character(),
                                     stringsAsFactors = FALSE)

# Loop through categorical variables and store results
for (var in categorical_vars) {
  summary_table <- mydata %>%
    group_by(!!sym(var)) %>% #group based on var
    summarise(N = n()) %>%
    mutate(Percentage = round((N / sum(N)) * 100, 1)) %>% #calculate % and round to 1 decimal
    arrange(desc(N)) %>% #arranging table in descinding order
    mutate(Categorical = var, #assign var to categorical
           Category = as.character(!!sym(var)),
           `N (%)` = paste0(N, " (", Percentage, "%)")) %>%
    select(Categorical, Category, `N (%)`) # explicitly only these 3 columns

  # Append to the categorical summary dataframe
  categorical_summary_df <- bind_rows(categorical_summary_df, summary_table)
}

print(categorical_summary_df)
# (ii) Analyzing Numeric Variables
# ----------------------------------------------

# Print header for numeric summary
cat("\n", "===================================", "\n")
cat("          NUMERICAL SUMMARY          ", "\n")
cat(      "===================================", "\n")


# Ensure only existing columns are processed
existing_numeric_columns <- intersect(numeric_columns, colnames(mydata))

if (length(existing_numeric_columns) == 0) {
  stop("No matching numeric columns found in dataset. Please check column names.")
}

# Convert valid numeric columns to numeric type
for (col in existing_numeric_columns) {
  mydata[[col]] <- as.numeric(as.character(mydata[[col]]))
}


for (col in numeric_columns) {
  if (!col %in% names(mydata)) {
    warning(paste("Column", col, "not found in dataset. Skipping..."))
    next  # Skip missing columns
  }

  # Convert to character first to avoid factor issues
  mydata[[col]] <- as.character(mydata[[col]])

  # Replace non-numeric values with NA
  mydata[[col]][!grepl("^[0-9.]+$", mydata[[col]])] <- NA

  # Convert to numeric safely
  mydata[[col]] <- as.numeric(mydata[[col]])

  # Ensure column has valid numeric values
  if (all(is.na(mydata[[col]]))) {
    warning(paste("Column", col, "contains only NA values after conversion."))
  }
}

# Function to summarize numeric variables
numeric_summary <- function(column) {
  if (!(column %in% colnames(mydata))) {
    warning(paste("Column", column, "not found in dataset. Skipping..."))
    return(NULL)
  }

  column_data <- mydata[[column]]

  # Convert factor/character to numeric (if possible)
  if (!is.numeric(column_data)) {
    column_data <- suppressWarnings(as.numeric(as.character(column_data)))
  }

  # If column contains only NA, return NULL
  if (all(is.na(column_data)) || length(column_data) == 0) {
    warning(paste("Column", column, "contains only non-numeric values."))
    return(NULL)
  }

  N <- sum(!is.na(column_data)) # count number of non-missing values in column
  Missing <- sum(is.na(column_data)) # count missing value in column
  Total <- length(column_data) # total number of values (miss and non-missing)
  Missing_percent <- round((Missing / Total) * 100, 1) # calculate the percentage


  # Compute summary statistics
  summary_table <- data.frame(
    Feature = column,
    `N (% missing)` = paste0(N, " (", Missing_percent, "%)"),
    Min = round(min(column_data, na.rm = TRUE), 1),
    Max = round(max(column_data, na.rm = TRUE), 1),
    Mean = round(mean(column_data, na.rm = TRUE), 1),
    Median = round(median(column_data, na.rm = TRUE), 1),
    Skewness = round(skewness(column_data, na.rm = TRUE), 2)
  )

  return(summary_table)
}

# Define numeric variables
numeric_vars <- c("Hits", "Average.Request.Size.Bytes", "Attack.Window.Seconds",
                  "Average.Attacker.Payload.Entropy.Bits", "Attack.Source.IP.Address.Count",
                  "Average.ping.to.attacking.IP.milliseconds",
                  "Average.ping.variability",
                  "Individual.URLs.requested", "IP.Range.Trust.Score")

# Apply function and print results
numeric_summary_results <- map_dfr(numeric_vars, numeric_summary)

# Print numeric summary with header
cat("\n", "Numerical Summary Table:", "\n")


print(numeric_summary_results)




