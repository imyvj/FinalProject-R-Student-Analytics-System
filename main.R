# ==============================================================================
# File: main.R
# Author: Youjin Gumasing
# Project: Student Performance & Academic Analytics System
# ==============================================================================

APP_BANNER_TITLE <- "STUDENT PERFORMANCE & ACADEMIC ANALYTICS SYSTEM - FINAL v1.0"

# Align working directory automatically when run inside RStudio
if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
  active_path <- tryCatch(rstudioapi::getSourceEditorContext()$path, error = function(e) "")
  if (nzchar(active_path)) {
    setwd(dirname(active_path))
  }
}

# Load all 5 team modules
source("01_schema_and_utils.R")
source("02_create_read_filter.R")
source("03_update_delete_csv.R")
source("04_statistical_summary.R")
source("05_visualizations.R")

run_student_analytics_system <- function() {
  # Strictly initialize with 0 pre-defined records (empty 10-column data.frame)
  student_records <- init_student_records()
  state_env <- new.env(parent = emptyenv())
  state_env$last_id <- 2026000L

  cat("\n========================================================================\n")
  cat(sprintf("  %s\n", APP_BANNER_TITLE))
  cat("  Initialized in-memory data.frame with 0 records and 10 columns.\n")
  cat("========================================================================\n")

  repeat {
    cat("\n------------------------ [MAIN CONSOLE MENU] ---------------------------\n")
    cat(sprintf("  Active In-Memory Records: %d\n", nrow(student_records)))
    cat("------------------------------------------------------------------------\n")
    cat("  [1] Add Student Record (Create)\n")
    cat("  [2] View All Records & Schema (Read)\n")
    cat("  [3] Search / Filter Records (dplyr::filter by Program or Remarks)\n")
    cat("  [4] Update Student Grades (Auto-Recalculates FinalAverage & Remarks)\n")
    cat("  [5] Delete Student Record\n")
    cat("  [6] Descriptive Statistical Summary (Overall & Per-Program)\n")
    cat("  [7] Generate & Save ggplot2 Visualizations (Bar & Regression Scatter)\n")
    cat("  [8] Save / Export Records to CSV (write.csv)\n")
    cat("  [9] Load Records from CSV (read.csv)\n")
    cat("  [0] Exit System\n")
    cat("------------------------------------------------------------------------\n")

    choice <- trimws(readline("Enter menu choice [0-9]: "))

    if (choice == "1") {
      student_records <- add_student_record(student_records, state_env)
    } else if (choice == "2") {
      view_all_records(student_records)
    } else if (choice == "3") {
      search_filter_records(student_records)
    } else if (choice == "4") {
      student_records <- update_student_grades(student_records)
    } else if (choice == "5") {
      student_records <- delete_student_record(student_records)
    } else if (choice == "6") {
      generate_statistical_summary(student_records)
    } else if (choice == "7") {
      generate_visualizations(student_records)
    } else if (choice == "8") {
      save_records_csv(student_records)
    } else if (choice == "9") {
      student_records <- load_records_csv(student_records, state_env)
    } else if (choice == "0") {
      cat("\nExiting Student Performance & Academic Analytics System. Goodbye!\n")
      break
    } else {
      cat("  [Invalid Choice] Please enter a number from 0 to 9.\n")
    }
  }

  invisible(student_records)
}

# Automatically launch interactive console menu
if (interactive()) {
  run_student_analytics_system()
}
