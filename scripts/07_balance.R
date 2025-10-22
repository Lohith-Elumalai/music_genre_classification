# scripts/07_balance.R
# --------------------------------------------------------------
# Balance multi-class dataset manually by equalizing class counts
# --------------------------------------------------------------

library(dplyr)

train <- readRDS("output/models/train_scaled.rds")

cat("⚖️ Balancing multi-class dataset manually...\n")

# Count how many samples per genre
counts <- train %>% count(Genre)
print(counts)

# Find max class size
max_n <- max(counts$n)

# Upsample minority classes using sampling with replacement
balanced <- train %>%
  group_by(Genre) %>%
  reframe(across(everything(), ~ .[sample(seq_along(.), max_n, replace = TRUE)])) %>%
  ungroup()

# Shuffle rows
balanced <- balanced[sample(nrow(balanced)), ]

# Save balanced dataset
saveRDS(balanced, "output/models/train_balanced.rds")

cat("✅ Class balancing complete (equalized all 10 genres to", max_n, "samples each).\n")
