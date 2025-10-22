library(rmarkdown)
rmarkdown::render("reports/analysis.Rmd", output_dir="reports")
cat("✅ Report generated at reports/analysis.html\n")
