# ==============================================================================
# File: 04_statistical_summary.R
# Author: Raycel Maratas
# Module: Descriptive Statistical Analysis (Overall & Per-Program via dplyr)
# ==============================================================================

generate_statistical_summary <- function(df) {
  if (nrow(df) == 0) {
    cat("\n  [Notice] Cannot compute statistics on an empty dataset (0 records).\n")
    return(invisible(NULL))
  }

  # 1. Overall Summary Metrics
  total_n      <- nrow(df)
  overall_mean <- mean(df$FinalAverage, na.rm = TRUE)
  overall_med  <- median(df$FinalAverage, na.rm = TRUE)
  overall_sd   <- if (total_n > 1) sd(df$FinalAverage, na.rm = TRUE) else NA_real_
  overall_max  <- max(df$FinalAverage, na.rm = TRUE)
  overall_min  <- min(df$FinalAverage, na.rm = TRUE)
  passed_cnt   <- sum(df$Remarks == "Passed", na.rm = TRUE)
  failed_cnt   <- sum(df$Remarks == "Failed", na.rm = TRUE)
  pass_rate    <- (passed_cnt / total_n) * 100

  top_students <- paste(df$FullName[df$FinalAverage == overall_max], collapse = ", ")
  low_students <- paste(df$FullName[df$FinalAverage == overall_min], collapse = ", ")

  cat("\n================================================================================\n")
  cat("               DESCRIPTIVE STATISTICAL SUMMARY REPORT                           \n")
  cat("================================================================================\n")
  cat(" [A] OVERALL ACADEMIC PERFORMANCE\n")
  cat("--------------------------------------------------------------------------------\n")
  cat(sprintf("  Total Students Encoded   : %d\n", total_n))
  cat(sprintf("  Mean Final Average       : %.2f\n", overall_mean))
  cat(sprintf("  Median Final Average     : %.2f\n", overall_med))
  cat(sprintf("  Standard Deviation (sd)  : %s\n",
              ifelse(is.na(overall_sd), "N/A (requires n >= 2)", sprintf("%.2f", overall_sd))))
  cat(sprintf("  Highest Final Average    : %.2f (%s)\n", overall_max, top_students))
  cat(sprintf("  Lowest Final Average     : %.2f (%s)\n", overall_min, low_students))
  cat(sprintf("  Passed / Failed Count    : %d Passed | %d Failed\n", passed_cnt, failed_cnt))
  cat(sprintf("  Overall Passing Rate     : %.2f%%\n", pass_rate))

  # 2. Per-Program Breakdown using dplyr::group_by & dplyr::summarise
  prog_stats <- df %>%
    dplyr::group_by(Program) %>%
    dplyr::summarise(
      Students  = dplyr::n(),
      Mean      = round(mean(FinalAverage, na.rm = TRUE), 2),
      Median    = round(median(FinalAverage, na.rm = TRUE), 2),
      SD        = ifelse(dplyr::n() > 1, sprintf("%.2f", sd(FinalAverage, na.rm = TRUE)), "N/A(n=1)"),
      Highest   = round(max(FinalAverage, na.rm = TRUE), 2),
      Lowest    = round(min(FinalAverage, na.rm = TRUE), 2),
      Passed    = sum(Remarks == "Passed", na.rm = TRUE),
      Failed    = sum(Remarks == "Failed", na.rm = TRUE),
      PassRate  = sprintf("%.2f%%", (sum(Remarks == "Passed", na.rm = TRUE) / dplyr::n()) * 100),
      .groups   = "drop"
    ) %>%
    dplyr::arrange(Program)

  cat("\n--------------------------------------------------------------------------------\n")
  cat(" [B] PER-PROGRAM STATISTICAL BREAKDOWN (dplyr::group_by)\n")
  cat("--------------------------------------------------------------------------------\n")
  print(as.data.frame(prog_stats), row.names = FALSE, right = FALSE)
  cat("================================================================================\n")

  invisible(prog_stats)
}
