Student Performance & Academic Analytics System (RStudio)

A modular, menu-driven R application managing a 10-column in-memory `student_records` data.frame with bidirectional CSV persistence, `dplyr` descriptive statistical summaries, and `ggplot2` data visualizations.

## Group Members & Assigned Modules

1. **Youjin** — `main.R` & `01_schema_and_utils.R` (10-Column Schema, Validation Utilities & Main Console Controller)
2. **Emman** — `02_create_read_filter.R` (Create, Read & `dplyr::filter` Search/Filter Module)
3. **Aira** — `03_update_delete_csv.R` (Update Grades with Auto-Recalculation, Delete Record & CSV Persistence)
4. **Raycel** — `04_statistical_summary.R` (Overall & Per-Program Descriptive Statistical Analysis)
5. **Hannahlette** — `05_visualizations.R` (`ggplot2` Grouped Bar Chart & Regression Scatter Plot)

## How to Run in RStudio

1. Install dependencies once: `install.packages(c("dplyr", "ggplot2"))`
2. Open `main.R` in RStudio and click **Source** (or run `source("main.R")` in the Console)
