# ==========================================
# 🎨 GTZAN Music Genre - Enhanced EDA (Fixed Version)
# ==========================================

cat("📊 Starting Enhanced EDA...\n")

# --- Libraries ---
library(tidyverse)
library(corrplot)
library(GGally)
library(gridExtra)
library(ggplot2)
library(RColorBrewer)
library(reshape2)
library(caret)
library(patchwork)
library(vip)

# --- Output Directory ---
fig_dir <- "output/figures"
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# --- Load Data ---
data_path <- "output/data/gtzan_processed.rds"
if (!file.exists(data_path)) stop("❌ Processed dataset not found. Run analysis_master.R first.")
df <- readRDS(data_path)
cat("✅ Loaded processed dataset with", nrow(df), "rows and", ncol(df), "columns.\n")

# --- Summary ---
summary_file <- file.path("output", "data_summary.txt")
capture.output(summary(df), file = summary_file)
cat("✅ Summary statistics saved to:", summary_file, "\n")

# --- Columns ---
cat("📋 Columns:\n")
print(names(df))

# ===============================
# 1️⃣ Genre distribution
# ===============================
p1 <- ggplot(df, aes(x = Genre, fill = Genre)) +
  geom_bar() +
  theme_minimal() +
  labs(title = "Distribution of Music Genres", x = "Genre", y = "Count") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave(file.path(fig_dir, "01_genre_distribution.png"), plot = p1, width = 8, height = 6)

# ===============================
# 2️⃣ Correlation Matrix
# ===============================
num_cols <- df %>% select(where(is.numeric)) %>% names()
corr_mat <- cor(df[, num_cols])
png(file.path(fig_dir, "02_correlation_matrix.png"), width = 1000, height = 800)
corrplot(corr_mat, method = "color", tl.cex = 0.6)
dev.off()

# ===============================
# 3️⃣ PCA
# ===============================
pca <- prcomp(df[, num_cols], center = TRUE, scale. = TRUE)
p_pca <- as.data.frame(pca$x[, 1:2])
p_pca$Genre <- df$Genre
p3 <- ggplot(p_pca, aes(PC1, PC2, color = Genre)) +
  geom_point(alpha = 0.7) +
  theme_minimal() +
  labs(title = "PCA - First Two Components")
ggsave(file.path(fig_dir, "03_pca_scatter.png"), plot = p3, width = 8, height = 6)

# ===============================
# 4️⃣ Feature Histograms
# ===============================
num_sample <- sample(num_cols, min(10, length(num_cols)))
for (col in num_sample) {
  p <- ggplot(df, aes(x = .data[[col]], fill = Genre)) +
    geom_histogram(bins = 30, alpha = 0.7, position = "identity") +
    theme_minimal() +
    labs(title = paste("Distribution of", col), x = col, y = "Frequency")
  ggsave(file.path(fig_dir, paste0("04_hist_", col, ".png")), plot = p, width = 8, height = 6)
}

# ===============================
# 5️⃣ Boxplots
# ===============================
for (col in num_sample[1:5]) {
  p <- ggplot(df, aes(x = Genre, y = .data[[col]], fill = Genre)) +
    geom_boxplot(outlier.alpha = 0.3) +
    theme_minimal() +
    labs(title = paste("Boxplot of", col, "by Genre"), x = "Genre", y = col) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))
  ggsave(file.path(fig_dir, paste0("05_boxplot_", col, ".png")), plot = p, width = 8, height = 6)
}

# ===============================
# 6️⃣ Pair Plot
# ===============================
p6 <- ggpairs(df[sample(num_cols, min(5, length(num_cols)))])
png(file.path(fig_dir, "06_pairplot.png"), width = 900, height = 900)
print(p6)
dev.off()

# ===============================
# 7️⃣ Genre Mean Feature Heatmap
# ===============================
genre_means <- df %>%
  group_by(Genre) %>%
  summarize(across(all_of(num_cols), \(x) mean(x, na.rm = TRUE)))
heat_data <- as.data.frame(genre_means)
rownames(heat_data) <- heat_data$Genre
heat_data <- heat_data[, -1]
png(file.path(fig_dir, "07_genre_heatmap.png"), width = 1000, height = 800)
corrplot(cor(t(heat_data)), is.corr = FALSE, tl.cex = 0.7, title = "Mean Feature Values by Genre")
dev.off()

# ===============================
# 8️⃣ Top Features by Variance (Fixed)
# ===============================
var_df <- data.frame(
  Feature = num_cols,
  Variance = apply(df[, num_cols], 2, var)
) %>% as_tibble()

p8 <- var_df %>%
  arrange(desc(Variance)) %>%
  head(15) %>%
  ggplot(aes(x = reorder(Feature, Variance), y = Variance)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  theme_minimal() +
  labs(title = "Top 15 Most Variable Features")
ggsave(file.path(fig_dir, "08_top_variance_features.png"), plot = p8, width = 8, height = 6)

# ===============================
# 9️⃣ Feature Means by Genre
# ===============================
sel_features <- sample(num_cols, 5)
df_mean <- df %>%
  group_by(Genre) %>%
  summarize(across(all_of(sel_features), \(x) mean(x, na.rm = TRUE))) %>%
  pivot_longer(-Genre, names_to = "Feature", values_to = "Mean")

p9 <- ggplot(df_mean, aes(x = Genre, y = Mean, fill = Genre)) +
  geom_bar(stat = "identity", position = "dodge") +
  facet_wrap(~Feature, scales = "free") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(title = "Mean Feature Values by Genre")
ggsave(file.path(fig_dir, "09_feature_means_by_genre.png"), plot = p9, width = 10, height = 7)

# ===============================
# 🔟 Density Plots
# ===============================
for (col in sel_features) {
  p <- ggplot(df, aes(x = .data[[col]], color = Genre, fill = Genre)) +
    geom_density(alpha = 0.3) +
    theme_minimal() +
    labs(title = paste("Density Plot of", col))
  ggsave(file.path(fig_dir, paste0("10_density_", col, ".png")), plot = p, width = 8, height = 6)
}

# ===============================
# ✅ Wrap-up
# ===============================
cat("✅ EDA complete — all figures saved to:", fig_dir, "\n")
