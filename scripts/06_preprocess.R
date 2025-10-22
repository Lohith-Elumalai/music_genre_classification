# --------------------------------------------------------------
# scripts/05_preprocessing.R
# Data cleaning, scaling, and preparation for model training
# --------------------------------------------------------------

library(dplyr)
library(caret)

cat("🧹 Starting preprocessing...\n")

# Load raw dataset (created in 04_load_data.R)
df <- readRDS("output/data/gtzan_raw.rds")

# --------------------------------------------------------------
# 1️⃣ Remove non-predictive columns
# --------------------------------------------------------------
if ("filename" %in% names(df)) {
  df <- df %>% select(-filename)
  cat("🧹 Removed 'filename' column (non-predictive ID)\n")
}

# --------------------------------------------------------------
# 2️⃣ Handle missing values (if any)
# --------------------------------------------------------------
df <- df %>% mutate_all(~ ifelse(is.na(.), median(., na.rm = TRUE), .))
cat("✅ Missing values handled (replaced with medians where needed)\n")

# --------------------------------------------------------------
# 3️⃣ Remove zero-variance numeric columns
# --------------------------------------------------------------
num_cols <- names(df)[sapply(df, is.numeric)]

zero_var_cols <- num_cols[sapply(df[num_cols], function(x) sd(x, na.rm = TRUE) == 0)]
if (length(zero_var_cols) > 0) {
  cat("⚠️ Removing zero-variance columns:", paste(zero_var_cols, collapse = ", "), "\n")
  df <- df %>% select(-all_of(zero_var_cols))
}

# --------------------------------------------------------------
# 4️⃣ Scale and center numeric features
# --------------------------------------------------------------
num_cols <- names(df)[sapply(df, is.numeric)]  # refresh numeric columns after removal
preproc <- caret::preProcess(df[, num_cols], method = c("center", "scale"))
df_scaled <- predict(preproc, df)

cat("✅ Data scaled and centered.\n")

# --------------------------------------------------------------
# 5️⃣ Encode Genre as factor (target variable)
# --------------------------------------------------------------
if ("label" %in% names(df_scaled)) {
  df_scaled <- df_scaled %>% rename(Genre = label)
}
df_scaled$Genre <- as.factor(df_scaled$Genre)

cat("✅ Target variable set as factor: Genre\n")

# --------------------------------------------------------------
# 6️⃣ Save processed dataset
# --------------------------------------------------------------
saveRDS(df_scaled, "output/data/gtzan_processed.rds")
cat("💾 Processed dataset saved to output/data/gtzan_processed.rds\n")

cat("✅ Preprocessing complete.\n")
