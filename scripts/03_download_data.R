# --------------------------------------------------------------
# scripts/03_download_data.R
# GTZAN Dataset Downloader + Verifier
# --------------------------------------------------------------

library(reticulate)

# Automatically install kagglehub if not available
if (!reticulate::py_module_available("kagglehub")) {
  cat("📦 Installing Python module: kagglehub ...\n")
  reticulate::py_install("kagglehub")
}

# Import kagglehub
kagglehub <- import("kagglehub")

# Ensure the /data directory exists
if (!dir.exists("data")) dir.create("data")

cat("⬇️ Downloading GTZAN dataset...\n")

# Download dataset
path <- kagglehub$dataset_download("andradaolteanu/gtzan-dataset-music-genre-classification")

cat("📂 Dataset path:", path, "\n")

# --------------------------------------------------------------
# Look for CSV files in multiple possible locations
# --------------------------------------------------------------

# Search recursively for the two CSV files inside the download path
all_files <- list.files(path, pattern = "features_.*\\.csv$", recursive = TRUE, full.names = TRUE)

# Find matching paths
file_3 <- all_files[grepl("features_3_sec\\.csv$", all_files)]
file_30 <- all_files[grepl("features_30_sec\\.csv$", all_files)]

# --------------------------------------------------------------
# Copy to local /data folder
# --------------------------------------------------------------

if (length(file_3) > 0) {
  file.copy(file_3[1], "data/features_3_sec.csv", overwrite = TRUE)
  cat("✅ features_3_sec.csv copied to /data\n")
} else {
  cat("❌ features_3_sec.csv not found in Kaggle dataset path.\n")
}

if (length(file_30) > 0) {
  file.copy(file_30[1], "data/features_30_sec.csv", overwrite = TRUE)
  cat("✅ features_30_sec.csv copied to /data\n")
} else {
  cat("❌ features_30_sec.csv not found in Kaggle dataset path.\n")
}

# --------------------------------------------------------------
# Verify that both files are available locally
# --------------------------------------------------------------

if (file.exists("data/features_3_sec.csv") && file.exists("data/features_30_sec.csv")) {
  cat("✅ Verified dataset files: both CSVs available in /data.\n")
} else {
  stop("❌ ERROR: One or both dataset files are missing. Check your Kaggle download.")
}
