# ==============================================================================
# File: 02_create_read_filter.R
# Author: Emmanuel Jesus Ducusin
# Module: Create (Add Record), Read (View All), and Search/Filter (dplyr::filter)
# ==============================================================================

# CREATE: Add a new student record interactively
add_student_record <- function(df, state_env) {
  cat("\n--- [ADD NEW STUDENT RECORD] ---\n")
  cat("Press [Enter] after each field. Type 'CANCEL' as Full Name to abort.\n")

  full_name <- prompt_non_empty_text("Full Name                 : ")
  if (toupper(full_name) == "CANCEL") {
    cat("  [Cancelled] Returning to main menu.\n")
    return(df)
  }

  program    <- prompt_program("Program (e.g., BSIT/BSCS) : ")
  year_level <- prompt_integer_range("Year Level (1 to 4)       : ", 1L, 4L)
  midterm    <- prompt_numeric_range("Midterm Grade (0-100)     : ", 0, 100)
  final_exam <- prompt_numeric_range("Final Exam Grade (0-100)  : ", 0, 100)
  attendance <- prompt_numeric_range("Attendance Rate % (0-100) : ", 0, 100)

  new_id     <- get_next_student_id(df, state_env)
  final_avg  <- compute_final_average(midterm, final_exam)
  remarks    <- compute_remarks(final_avg)
  rec_date   <- Sys.Date()

  new_record <- data.frame(
    StudentId      = as.integer(new_id),
    FullName       = as.character(full_name),
    Program        = as.character(program),
    YearLevel      = as.integer(year_level),
    MidtermGrade   = as.numeric(midterm),
    FinalExamGrade = as.numeric(final_exam),
    AttendanceRate = as.numeric(attendance),
    FinalAverage   = as.numeric(final_avg),
    Remarks        = as.character(remarks),
    DateRecorded   = rec_date,
    stringsAsFactors = FALSE
  )

  df <- rbind(df, new_record)
  rownames(df) <- NULL

  cat(sprintf(
    "\n  [Success] Record added! StudentId: %d | FinalAverage: %.2f | Remarks: %s | Date: %s\n",
    new_id, final_avg, remarks, format(rec_date, "%Y-%m-%d")
  ))
  return(df)
}

# READ: View all records and optionally inspect 10-column R data types
view_all_records <- function(df) {
  print_records_table(df, "ALL STUDENT PERFORMANCE RECORDS")
  show_str <- toupper(trimws(readline("Show 10-column data.frame structure via str()? (Y/N, default N): ")))
  if (show_str == "Y") {
    cat("\n--- [DATA MODEL STRUCTURE: str(student_records)] ---\n")
    str(df)
  }
}

# SEARCH / FILTER: Filter records by Program or Remarks using dplyr::filter
search_filter_records <- function(df) {
  if (nrow(df) == 0) {
    cat("\n  [Notice] No records available to search or filter. Add or load records first.\n")
    return(invisible(NULL))
  }

  cat("\n--- [SEARCH & FILTER RECORDS (dplyr::filter)] ---\n")
  cat("  [1] Filter by Program (e.g., BSIT, BSCS, BSIS)\n")
  cat("  [2] Filter by Remarks (Passed / Failed)\n")
  cat("  [3] Combined Filter (Program AND Remarks)\n")
  cat("  [4] Search by Student Name Keyword\n")
  cat("  [0] Back to Main Menu\n")

  choice <- trimws(readline("Select filter option: "))

  if (choice == "1") {
    avail <- paste(sort(unique(df$Program)), collapse = ", ")
    target_prog <- toupper(trimws(readline(sprintf("Enter Program (%s): ", avail))))
    filtered <- df %>% dplyr::filter(toupper(Program) == target_prog)
    print_records_table(filtered, sprintf("FILTERED BY PROGRAM: %s", target_prog))

  } else if (choice == "2") {
    target_rem <- trimws(readline("Enter Remarks (Passed / Failed): "))
    filtered <- df %>% dplyr::filter(tolower(Remarks) == tolower(target_rem))
    print_records_table(filtered, sprintf("FILTERED BY REMARKS: %s", toupper(target_rem)))

  } else if (choice == "3") {
    target_prog <- toupper(trimws(readline("Enter Program (e.g., BSIT): ")))
    target_rem  <- trimws(readline("Enter Remarks (Passed / Failed): "))
    filtered <- df %>%
      dplyr::filter(
        toupper(Program) == target_prog,
        tolower(Remarks) == tolower(target_rem)
      )
    print_records_table(filtered, sprintf("FILTERED: %s & %s", target_prog, toupper(target_rem)))

  } else if (choice == "4") {
    kw <- trimws(readline("Enter name keyword: "))
    filtered <- df %>% dplyr::filter(grepl(kw, FullName, ignore.case = TRUE))
    print_records_table(filtered, sprintf("NAME SEARCH: '%s'", kw))

  } else if (choice != "0") {
    cat("  [Notice] Invalid filter option selected.\n")
  }
}