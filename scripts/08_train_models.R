# --------------------------------------------------------------
# scripts/08_train_models.R
# Train Random Forest and XGBoost models (final version)
# --------------------------------------------------------------

library(caret)
library(xgboost)
library(ranger)
library(dplyr)
library(MLmetrics)

cat("\n============================\n")
cat("🧠 MODEL TRAINING STARTED (Stable/Fast)\n")
cat("============================\n\n")

train <- readRDS("output/data/gtzan_processed.rds")

# Drop non-predictive columns if present
drop_cols <- c("filename", "track_id", "id")
train <- train %>% select(-any_of(drop_cols))

# Split train/test
set.seed(123)
index <- createDataPartition(train$Genre, p = 0.8, list = FALSE)
train_data <- train[index, ]
test_data  <- train[-index, ]

# Save for later evaluation
saveRDS(train_data, "output/models/train_balanced.rds")
saveRDS(test_data, "output/models/test_balanced.rds")

# --- Random Forest ---------------------------------------------------------
cat("🟢 [1/2] Training Random Forest via ranger...\n")

ctrl <- trainControl(method = "cv", number = 3, verboseIter = TRUE)
rf_grid <- expand.grid(mtry = c(5, 10), splitrule = "gini", min.node.size = 5)

rf_fit <- train(
  Genre ~ ., data = train_data,
  method = "ranger",
  trControl = ctrl,
  tuneGrid = rf_grid,
  importance = "impurity"
)

cat("✅ Random Forest training complete.\n")
cat("   Best mtry:", rf_fit$bestTune$mtry, "\n")
cat("   Accuracy:", round(max(rf_fit$results$Accuracy), 4), "\n")

saveRDS(rf_fit, "output/models/rf_fit.rds")

# --- XGBoost ---------------------------------------------------------------
cat("\n⚡ [2/2] Training XGBoost (compact grid)...\n")

xgb_grid <- expand.grid(
  nrounds = 50,
  max_depth = 3,
  eta = 0.2,
  gamma = 0,
  colsample_bytree = 0.8,
  min_child_weight = 1,
  subsample = 0.8
)

xgb_fit <- train(
  Genre ~ ., data = train_data,
  method = "xgbTree",
  trControl = ctrl,
  tuneGrid = xgb_grid,
  verbose = FALSE
)

cat("✅ XGBoost training complete.\n")
cat("   Accuracy:", round(max(xgb_fit$results$Accuracy), 4), "\n")

saveRDS(xgb_fit, "output/models/xgb_fit.rds")

cat("\n🏁 All models trained successfully!\n")
cat("============================\n")
 