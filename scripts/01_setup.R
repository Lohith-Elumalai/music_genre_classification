# Create necessary folders
set.seed(123)
options(stringsAsFactors = FALSE)

folders <- c("data","scripts","output","output/figures","output/models","output/metrics","reports")
for (f in folders) if (!dir.exists(f)) dir.create(f, recursive = TRUE)

cat("✅ Folder structure ready.\n")
