# --------------------------------------------------------------
# scripts/09_evaluate_models.R
# Evaluate trained models (final fixed)
# --------------------------------------------------------------

library(caret)
library(MLmetrics)
library(ggplot2)
library(dplyr)

cat("📊 Starting model evaluation...\n")

train_data <- readRDS("output/models/train_balanced.rds")
test_data  <- readRDS("output/models/test_balanced.rds")
rf_fit     <- readRDS("output/models/rf_fit.rds")
xgb_fit    <- readRDS("output/models/xgb_fit.rds")

# Ensure matching column structure
common_cols <- intersect(names(train_data), names(test_data))
train_data  <- train_data[, common_cols]
test_data   <- test_data[, common_cols]

cat("✅ Verified identical column structure for training and test sets.\n")

# Predictions
cat("🎯 Predicting with Random Forest...\n")
rf_pred <- predict(rf_fit, newdata = test_data)

cat("🎯 Predicting with XGBoost...\n")
xgb_pred <- predict(xgb_fit, newdata = test_data)

# Accuracies
rf_acc  <- mean(rf_pred == test_data$Genre)
xgb_acc <- mean(xgb_pred == test_data$Genre)

cat("\n✅ Accuracy (Random Forest):", round(rf_acc, 4), "\n")
cat("✅ Accuracy (XGBoost):", round(xgb_acc, 4), "\n\n")

# Confusion matrices
cat("📉 Confusion Matrix - Random Forest:\n")
print(confusionMatrix(rf_pred, test_data$Genre))

cat("\n📉 Confusion Matrix - XGBoost:\n")
print(confusionMatrix(xgb_pred, test_data$Genre))

# Save and plot comparison
results <- data.frame(Model = c("Random Forest", "XGBoost"),
                      Accuracy = c(rf_acc, xgb_acc))
write.csv(results, "output/models/model_comparison.csv", row.names = FALSE)

p <- ggplot(results, aes(x = Model, y = Accuracy, fill = Model)) +
  geom_bar(stat = "identity", width = 0.5) +
  geom_text(aes(label = round(Accuracy, 3)), vjust = -0.5, size = 5) +
  ylim(0, 1) +
  theme_minimal(base_size = 14) +
  ggtitle("Model Accuracy Comparison")

dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
ggsave("output/figures/model_comparison.png", p, width = 7, height = 5)

cat("📈 Accuracy comparison saved to output/figures/model_comparison.png\n")
cat("💾 Metrics saved to output/models/model_comparison.csv\n")
cat("✅ Evaluation complete.\n")
