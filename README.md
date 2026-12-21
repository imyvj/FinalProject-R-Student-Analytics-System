# Student Performance & Academic Analytics System (RStudio)

A modular, menu-driven R application for managing student academic records, persisting them to and from CSV, computing descriptive statistics with `dplyr`, and generating `ggplot2` visualizations. The system runs entirely in the RStudio Console and stores all active records in a 10-column in-memory `data.frame` named `student_records`.

---

## Project Overview

The Student Performance & Academic Analytics System is a final project for **COMP 036: R Programming**. It provides a complete console-based workflow for encoding, viewing, searching, updating, deleting, saving, loading, analyzing, and visualizing student performance data. The system starts with **0 records** and requires all data to be entered interactively or loaded from a CSV file.

The program computes each student's weighted final average and pass/fail status automatically, validates all user input before storing it, and produces both tabular statistical summaries and two charts saved as high-resolution PNG files.

---

## Group Members & Assigned Modules

1. **Youjin** — `main.R` & `01_schema_and_utils.R` (10-Column Schema, Validation Utilities & Main Console Controller)
2. **Emman** — `02_create_read_filter.R` (Create, Read & `dplyr::filter` Search/Filter Module)
3. **Aira** — `03_update_delete_csv.R` (Update Grades with Auto-Recalculation, Delete Record & CSV Persistence)
4. **Raycel** — `04_statistical_summary.R` (Overall & Per-Program Descriptive Statistical Analysis)
5. **Hannahlette** — `05_visualizations.R` (`ggplot2` Grouped Bar Chart & Regression Scatter Plot)

---

## Features

- **Create:** Add new student records with validated input for FullName, Program, YearLevel, MidtermGrade, FinalExamGrade, and AttendanceRate.
- **Read:** View all records in a formatted table.
- **Search/Filter:** Filter records by Program or Remarks using `dplyr::filter()`, with case-insensitive matching.
- **Update:** Modify MidtermGrade and FinalExamGrade for an existing StudentId; FinalAverage and Remarks are recalculated automatically.
- **Delete:** Remove a record by StudentId after confirmation.
- **CSV Persistence:** Save records to `student_records.csv` with `write.csv()` and load them back with `read.csv()`, restoring correct column types.
- **Statistical Summary:** Compute overall and per-program mean, median, standard deviation, highest, lowest, and passing rate.
- **Visualizations:** Generate and save a grouped bar chart of Passed vs. Failed by Program and a regression scatter plot of AttendanceRate vs. FinalAverage.

---

## Data Model

The `student_records` data.frame has 10 strictly typed columns:

| Column | Type | Description |
|---|---|---|
| StudentId | integer | Auto-incrementing ID starting at 2026001; deleted IDs are never reused |
| FullName | character | Trimmed, non-empty, non-numeric full name |
| Program | character | Uppercase alphabetic code (2–12 letters), e.g., BSIT, BSCS, BSIS |
| YearLevel | integer | Whole number from 1 to 4 |
| MidtermGrade | numeric | 0.00 to 100.00, rounded to 2 decimal places |
| FinalExamGrade | numeric | 0.00 to 100.00, rounded to 2 decimal places |
| AttendanceRate | numeric | 0.0 to 100.0 |
| FinalAverage | numeric | `(MidtermGrade × 0.40) + (FinalExamGrade × 0.60)`, rounded to 2 decimal places |
| Remarks | character | `"Passed"` if FinalAverage ≥ 75.00, otherwise `"Failed"` |
| DateRecorded | Date | Stamped automatically via `Sys.Date()` in YYYY-MM-DD format |

**Computed fields:**
- **FinalAverage** = `(MidtermGrade × 0.40) + (FinalExamGrade × 0.60)`
- **Remarks** = `"Passed"` when `FinalAverage >= 75.00`; otherwise `"Failed"`

These are recalculated automatically after every add or update operation.

---

## File Structure

| File | Purpose |
|---|---|
| `main.R` | Main controller: sets working directory, sources scripts 01–05, displays the menu loop, and dispatches user choices |
| `01_schema_and_utils.R` | 10-column schema, `init_student_records()`, StudentId auto-increment state, and validation helpers |
| `02_create_read_filter.R` | `add_record()`, `view_records()`, `search_records()` |
| `03_update_delete_csv.R` | `update_grades()`, `delete_record()`, `save_csv()`, `load_csv()` |
| `04_statistical_summary.R` | `show_statistics()` — overall and per-program descriptive statistics |
| `05_visualizations.R` | `generate_visualizations()` — grouped bar chart and regression scatter plot |
| `sample_students.csv` | 12-student sample dataset for demonstration and testing |
| `README.md` | This file |
| `student_records.csv` | Generated when the user selects Save CSV |
| `plot1_passed_vs_failed_by_program.png` | Generated when the user selects Generate Visualizations |
| `plot2_attendance_vs_final_average.png` | Generated when the user selects Generate Visualizations |

---

## Requirements

- **R** (version 4.x recommended)
- **RStudio**
- **dplyr** — data manipulation and filtering
- **ggplot2** — data visualization

Install the packages once:

```r
install.packages(c("dplyr", "ggplot2"))
```

---

## How to Run in RStudio

1. Install dependencies once: `install.packages(c("dplyr", "ggplot2"))`
2. Open `main.R` in RStudio and click **Source** (or run `source("main.R")` in the Console).
3. Set the working directory to the script location: **Session → Set Working Directory → To Source File Location**.
4. The interactive menu appears in the Console. Enter a menu number and press Enter.

**Important:** Re-sourcing `main.R` resets `student_records` to 0 rows. Load or add data after the final Source, then run statistics or visualizations in the same session.

---

## Menu Options

The exact option numbers depend on your `main.R` menu, but the system provides:

| Option | Function | Description |
|---|---|---|
| 1 | Add Record | Enter a new student record with validation |
| 2 | View All Records | Display all records in a table |
| 3 | Search/Filter | Filter by Program or Remarks |
| 4 | Update Grades | Modify grades for an existing StudentId |
| 5 | Delete Record | Remove a record by StudentId |
| 6 | Save CSV | Export `student_records` to `student_records.csv` |
| 7 | Generate Visualizations | Create and save the two ggplot2 charts |
| 8 | Statistical Summary | Compute overall and per-program statistics |
| 9 | Load CSV | Import records from a CSV file |
| 0 | Exit | Terminate the program |

---

## Validation Rules

All input is validated through `readline()` loops before being stored:

- **FullName:** must not be blank or purely numeric; trimmed before saving
- **Program:** 2–12 alphabetic characters; converted to uppercase
- **YearLevel:** whole integer from 1 to 4
- **MidtermGrade, FinalExamGrade, AttendanceRate:** numeric from 0 to 100
- **StudentId (for update/delete/search):** must be a valid integer

Invalid input is rejected with a message and the user is re-prompted. Typing `CANCEL` as the FullName cancels the add operation and returns to the menu.

---

## Statistical Summary

`show_statistics()` computes the following **overall** and **for each Program**:

- Mean FinalAverage
- Median FinalAverage
- Standard Deviation (`sd()`)
- Highest FinalAverage
- Lowest FinalAverage
- Passing Rate (%) = (Passed / Total) × 100

---

## Visualizations

Selecting **Generate Visualizations** runs `generate_visualizations()` in `05_visualizations.R` and saves two 300-DPI PNGs:

1. **`plot1_passed_vs_failed_by_program.png`** — Grouped bar chart of Passed (green) vs. Failed (red) counts by Program, with exact counts above each bar. All Program × Remarks combinations are pre-populated so programs with zero failures still show an explicit 0 label.
2. **`plot2_attendance_vs_final_average.png`** — Regression scatter plot of AttendanceRate (x) vs. FinalAverage (y), colored by Remarks, shaped by Program, with an OLS trendline, Pearson correlation *r* in the subtitle, and a dashed passing cutoff at 75.0.

If `student_records` has 0 rows, the function prints a notice and returns without plotting.

---

## Version Control Workflow

The project uses Git and GitHub with separate branches per member:

- `main` — integrated project version
- `GumasingYoujin` — schema, validation, main controller
- `DucusinEmmanuelJesus` — create, read, filter
- `RagonotAiraCatherine` — update, delete, CSV
- `MaratasRaycel` — statistics
- `DelgadoHannahlette` — visualizations

Each member commits and pushes to their branch, then opens a pull request to `main`. A merge conflict in `main.R` (`APP_BANNER_TITLE`) was resolved by accepting the updated Version 1.0 banner title.

**Common Git commands used:**

```bash
git status
git add .
git commit -m "message"
git push
git switch -c branch-name
```

---

## Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| "Cannot generate ggplot2 charts on an empty dataset" | `student_records` has 0 rows | Load `sample_students.csv` or add records before running visualizations |
| "File not found in working directory" | Working directory not set to script location | Session → Set Working Directory → To Source File Location |
| Records disappear after re-Source | `init_student_records()` resets to 0 rows on every Source | Add or load data after the final Source |
| Package not found | `dplyr` or `ggplot2` not installed | Run `install.packages(c("dplyr", "ggplot2"))` |
