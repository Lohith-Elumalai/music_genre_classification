# Install and load packages
packages <- c(
  "tidyverse","caret","xgboost","randomForest","ROSE","corrplot","dplyr",
  "vip","pROC","rmarkdown","kableExtra","janitor","reticulate","MLmetrics"
)


for(pkg in packages){
  if(!requireNamespace(pkg, quietly = TRUE)){
    install.packages(pkg, repos = "https://cloud.r-project.org")
  }
  library(pkg, character.only = TRUE)
}

cat("✅ Packages installed & loaded.\n")
