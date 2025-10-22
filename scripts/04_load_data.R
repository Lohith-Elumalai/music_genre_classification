library(dplyr)

cat("📂 Loading dataset: data/features_3_sec.csv \n")

# read the 3-second feature set
df <- read.csv("data/features_3_sec.csv")

cat("✅ Loaded", nrow(df), "rows and", ncol(df), "columns from features_3_sec.csv\n")

# make sure label column is treated as factor
if ("label" %in% names(df)) {
  df$label <- as.factor(df$label)
}

# save for preprocessing
if (!dir.exists("output/data")) dir.create("output/data", recursive = TRUE)
saveRDS(df, "output/data/gtzan_raw.rds")

cat("💾 Raw dataset saved to output/data/gtzan_raw.rds\n")