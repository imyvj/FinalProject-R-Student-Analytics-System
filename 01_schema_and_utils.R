# ==============================================================================
# File: 01_schema_and_utils.R
# Author: Youjin Gumasing
# Module: 10-Column Data Model Schema, Validation Helpers & Display Utilities
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(ggplot2)
})

# Initialize empty 10-column student_records data.frame (0 pre-defined records)
init_student_records <- function() {
  data.frame(
    StudentId      = integer(0),
    FullName       = character(0),
    Program        = character(0),
    YearLevel      = integer(0),
    MidtermGrade   = numeric(0),
    FinalExamGrade = numeric(0),
    AttendanceRate = numeric(0),
    FinalAverage   = numeric(0),
    Remarks        = character(0),
    DateRecorded   = as.Date(character(0)),
    stringsAsFactors = FALSE
  )
}

# Weighted grade formula: (MidtermGrade * 0.40) + (FinalExamGrade * 0.60)
compute_final_average <- function(midterm, final_exam) {
  round((as.numeric(midterm) * 0.40) + (as.numeric(final_exam) * 0.60), 2)
}

# Status threshold: "Passed" if FinalAverage >= 75.00, else "Failed"
compute_remarks <- function(final_avg) {
  ifelse(final_avg >= 75.00, "Passed", "Failed")
}

# Auto-increment unique StudentId starting at 2026001
get_next_student_id <- function(df, state_env) {
  current_max <- if (nrow(df) == 0) 2026000L else max(df$StudentId, na.rm = TRUE)
  next_id <- as.integer(max(current_max, state_env$last_id) + 1L)
  state_env$last_id <- next_id
  return(next_id)
}

# Validation: Non-empty text string
prompt_non_empty_text <- function(prompt_msg) {
  repeat {
    val <- trimws(readline(prompt_msg))
    if (nchar(val) > 0 && !grepl("^[0-9]+$", val)) {
      return(val)
    }
    cat("  [Validation Error] Input cannot be empty or purely numeric. Try again.\n")
  }
}

# Validation: Degree Program code (e.g., BSIT, BSCS, BSIS)
prompt_program <- function(prompt_msg) {
  repeat {
    val <- toupper(trimws(readline(prompt_msg)))
    if (grepl("^[A-Z]{2,12}$", val)) {
      return(val)
    }
    cat("  [Validation Error] Enter a valid program code using letters (e.g., BSIT, BSCS, BSIS).\n")
  }
}

# Validation: Integer within [min_val, max_val]
prompt_integer_range <- function(prompt_msg, min_val, max_val) {
  repeat {
    raw <- trimws(readline(prompt_msg))
    if (grepl("^[0-9]+$", raw)) {
      num <- as.integer(raw)
      if (!is.na(num) && num >= min_val && num <= max_val) {
        return(num)
      }
    }
    cat(sprintf("  [Validation Error] Please enter a whole number from %d to %d.\n", min_val, max_val))
  }
}

# Validation: Numeric score/rate within [min_val, max_val], optional blank to keep current
prompt_numeric_range <- function(prompt_msg, min_val = 0, max_val = 100,
                                 allow_blank = FALSE, current_val = NULL) {
  repeat {
    raw <- trimws(readline(prompt_msg))
    if (allow_blank && raw == "" && !is.null(current_val)) {
      return(as.numeric(current_val))
    }
    num <- suppressWarnings(as.numeric(raw))
    if (!is.na(num) && is.finite(num) && num >= min_val && num <= max_val) {
      return(round(num, 2))
    }
    cat(sprintf("  [Validation Error] Enter a numeric value between %.2f and %.2f.\n", min_val, max_val))
  }
}

# Formatted Console Table Output
print_records_table <- function(df, title = "STUDENT PERFORMANCE RECORDS") {
  cat("\n========================================================================================================\n")
  cat(sprintf(" %s (Total Records: %d)\n", title, nrow(df)))
  cat("========================================================================================================\n")

  if (nrow(df) == 0) {
    cat(" [Empty Dataset] 0 records currently in memory.\n")
    cat(" Schema Initialized (10 Columns): ", paste(names(df), collapse = ", "), "\n")
    cat("========================================================================================================\n")
    return(invisible(NULL))
  }

  display_df <- df
  display_df$MidtermGrade   <- sprintf("%.2f", display_df$MidtermGrade)
  display_df$FinalExamGrade <- sprintf("%.2f", display_df$FinalExamGrade)
  display_df$AttendanceRate <- sprintf("%.1f%%", display_df$AttendanceRate)
  display_df$FinalAverage   <- sprintf("%.2f", display_df$FinalAverage)
  display_df$DateRecorded   <- format(display_df$DateRecorded, "%Y-%m-%d")

  print(display_df, row.names = FALSE, right = FALSE)
  cat("========================================================================================================\n")
}
