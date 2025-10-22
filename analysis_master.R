###############################################################
# MAIN PIPELINE - MUSIC GENRE CLASSIFICATION (GTZAN)
###############################################################

source("scripts/01_setup.R")
source("scripts/02_packages.R")

# Choose dataset version: "3_sec" or "30_sec"
dataset_version <- "3_sec"
saveRDS(dataset_version, "output/models/dataset_version.rds")

source("scripts/03_download_data.R")
source("scripts/04_load_data.R")
source("scripts/05_eda.R")
source("scripts/06_preprocess.R")
source("scripts/07_balance.R")
source("scripts/08_train_models.R")
source("scripts/09_evaluate.R")
source("scripts/10_generate_report.R")

cat("\n🎉 Project implemented successfully using dataset:", dataset_version, "\n")
