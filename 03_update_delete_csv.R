# ==============================================================================
# File: 03_update_delete_csv.R
# Author: Aira Catherine Ragonot
# Module: Update Grades (Auto-Recalculate), Delete Record & CSV Persistence
# ==============================================================================

# UPDATE: Modify grades and automatically recalculate FinalAverage & Remarks
update_student_grades <- function(df) {
  if (nrow(df) == 0) {
    cat("\n  [Notice] No records available to update.\n")
    return(df)
  }

  cat("\n--- [UPDATE STUDENT GRADES] ---\n")
  raw_id <- trimws(readline("Enter StudentId to update (or 'C' to cancel): "))
  if (toupper(raw_id) == "C" || raw_id == "") {
    cat("  [Cancelled] Update aborted.\n")
    return(df)
  }

  target_id <- suppressWarnings(as.integer(raw_id))
  if (is.na(target_id)) {
    cat("  [Error] StudentId must be a valid integer (e.g., 2026001).\n")
    return(df)
  }

  idx <- which(df$StudentId == target_id)
  if (length(idx) == 0) {
    cat(sprintf("  [Not Found] No student found with StudentId %d.\n", target_id))
    return(df)
  }

  old_row <- df[idx, ]
  cat(sprintf(
    "  Selected: [%d] %s (%s - Year %d)\n",
    old_row$StudentId, old_row$FullName, old_row$Program, old_row$YearLevel
  ))
  cat(sprintf(
    "  Current : Midterm = %.2f | Final Exam = %.2f | Attendance = %.1f%% | FinalAvg = %.2f (%s)\n",
    old_row$MidtermGrade, old_row$FinalExamGrade, old_row$AttendanceRate,
    old_row$FinalAverage, old_row$Remarks
  ))
  cat("  (Tip: Press [Enter] without typing to keep a score unchanged.)\n")

  new_mid <- prompt_numeric_range(
    sprintf("  New Midterm Grade [%.2f]    : ", old_row$MidtermGrade),
    0, 100, allow_blank = TRUE, current_val = old_row$MidtermGrade
  )
  new_fin <- prompt_numeric_range(
    sprintf("  New Final Exam Grade [%.2f] : ", old_row$FinalExamGrade),
    0, 100, allow_blank = TRUE, current_val = old_row$FinalExamGrade
  )
  new_att <- prompt_numeric_range(
    sprintf("  New Attendance Rate [%.1f]  : ", old_row$AttendanceRate),
    0, 100, allow_blank = TRUE, current_val = old_row$AttendanceRate
  )

  # Automatic recalculation of FinalAverage and Remarks
  new_avg <- compute_final_average(new_mid, new_fin)
  new_rem <- compute_remarks(new_avg)

  df$MidtermGrade[idx]   <- as.numeric(new_mid)
  df$FinalExamGrade[idx] <- as.numeric(new_fin)
  df$AttendanceRate[idx] <- as.numeric(new_att)
  df$FinalAverage[idx]   <- as.numeric(new_avg)
  df$Remarks[idx]        <- as.character(new_rem)

  cat("\n  [Success] Grades updated and recalculated:\n")
  cat(sprintf("    BEFORE -> FinalAverage: %.2f | Remarks: %s\n", old_row$FinalAverage, old_row$Remarks))
  cat(sprintf("    AFTER  -> FinalAverage: %.2f | Remarks: %s\n", new_avg, new_rem))
  return(df)
}

# DELETE: Remove a student record by StudentId with confirmation
delete_student_record <- function(df) {
  if (nrow(df) == 0) {
    cat("\n  [Notice] No records available to delete.\n")
    return(df)
  }

  cat("\n--- [DELETE STUDENT RECORD] ---\n")
  raw_id <- trimws(readline("Enter StudentId to delete (or 'C' to cancel): "))
  if (toupper(raw_id) == "C" || raw_id == "") {
    cat("  [Cancelled] Deletion aborted.\n")
    return(df)
  }

  target_id <- suppressWarnings(as.integer(raw_id))
  if (is.na(target_id)) {
    cat("  [Error] StudentId must be a valid integer.\n")
    return(df)
  }

  idx <- which(df$StudentId == target_id)
  if (length(idx) == 0) {
    cat(sprintf("  [Not Found] No student found with StudentId %d.\n", target_id))
    return(df)
  }

  rec <- df[idx, ]
  cat(sprintf(
    "  Target Record: [%d] %s | %s | FinalAverage: %.2f (%s)\n",
    rec$StudentId, rec$FullName, rec$Program, rec$FinalAverage, rec$Remarks
  ))
  confirm <- toupper(trimws(readline("  Confirm permanent deletion? (Y/N): ")))

  if (confirm == "Y") {
    df <- df[df$StudentId != target_id, , drop = FALSE]
    rownames(df) <- NULL
    cat(sprintf("  [Deleted] Record %d (%s) removed. Remaining records: %d\n",
                target_id, rec$FullName, nrow(df)))
  } else {
    cat("  [Cancelled] Record was NOT deleted.\n")
  }
  return(df)
}

# CSV EXPORT: Persist in-memory data.frame to local CSV via write.csv()
save_records_csv <- function(df, default_file = "student_records.csv") {
  cat("\n--- [SAVE / EXPORT RECORDS TO CSV] ---\n")
  inp <- trimws(readline(sprintf("Enter CSV filename [Press Enter for '%s']: ", default_file)))
  filepath <- if (inp == "") default_file else inp
  if (!grepl("\\.csv$", filepath, ignore.case = TRUE)) {
    filepath <- paste0(filepath, ".csv")
  }

  tryCatch({
    write.csv(df, file = filepath, row.names = FALSE)
    cat(sprintf("  [Success] %d record(s) exported to '%s'.\n",
                nrow(df), normalizePath(filepath, mustWork = FALSE)))
  }, error = function(e) {
    cat(sprintf("  [Error] Failed to save CSV: %s\n", e$message))
  })
}

# CSV IMPORT: Load records from CSV via read.csv() and restore strict R column types
load_records_csv <- function(df, state_env, default_file = "student_records.csv") {
  cat("\n--- [LOAD RECORDS FROM CSV] ---\n")
  inp <- trimws(readline(sprintf("Enter CSV filename to load [Press Enter for '%s']: ", default_file)))
  filepath <- if (inp == "") default_file else inp

  if (!file.exists(filepath)) {
    cat(sprintf("  [Error] File '%s' not found in working directory (%s).\n", filepath, getwd()))
    return(df)
  }

  required_cols <- names(init_student_records())

  tryCatch({
    loaded <- read.csv(filepath, stringsAsFactors = FALSE)
    if (!all(required_cols %in% names(loaded))) {
      missing_cols <- setdiff(required_cols, names(loaded))
      cat(sprintf("  [Error] CSV is missing required columns: %s\n", paste(missing_cols, collapse = ", ")))
      return(df)
    }

    loaded <- loaded[, required_cols, drop = FALSE]

    if (nrow(loaded) == 0) {
      cat("  [Loaded] CSV contains 0 rows. Initialized empty 10-column dataset.\n")
      return(init_student_records())
    }

    # Restore exact R data types required by specification
    loaded$StudentId      <- as.integer(loaded$StudentId)
    loaded$FullName       <- trimws(as.character(loaded$FullName))
    loaded$Program        <- toupper(trimws(as.character(loaded$Program)))
    loaded$YearLevel      <- as.integer(loaded$YearLevel)
    loaded$MidtermGrade   <- round(as.numeric(loaded$MidtermGrade), 2)
    loaded$FinalExamGrade <- round(as.numeric(loaded$FinalExamGrade), 2)
    loaded$AttendanceRate <- round(as.numeric(loaded$AttendanceRate), 2)
    loaded$FinalAverage   <- compute_final_average(loaded$MidtermGrade, loaded$FinalExamGrade)
    loaded$Remarks        <- compute_remarks(loaded$FinalAverage)
    loaded$DateRecorded   <- as.Date(loaded$DateRecorded)
    rownames(loaded)      <- NULL

    state_env$last_id <- max(state_env$last_id, max(loaded$StudentId, na.rm = TRUE))

    cat(sprintf("  [Success] Loaded %d record(s) from '%s'.\n", nrow(loaded), filepath))
    return(loaded)
  }, error = function(e) {
    cat(sprintf("  [Error] Could not read CSV file: %s\n", e$message))
    return(df)
  })
}
