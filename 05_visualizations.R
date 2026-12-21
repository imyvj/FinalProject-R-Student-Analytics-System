# ==============================================================================
# File: 05_visualizations.R
# Author: Hannahlette Delgado
# Module: ggplot2 Data Visualizations (Grouped Bar Chart & Regression Scatter)
# ==============================================================================

# Plot 1: Bar Chart of Passed vs. Failed counts grouped by Program
create_pass_fail_bar_chart <- function(df) {
  all_combos <- expand.grid(
    Program = sort(unique(df$Program)),
    Remarks = c("Passed", "Failed"),
    stringsAsFactors = FALSE
  )

  counts_df <- df %>%
    dplyr::group_by(Program, Remarks) %>%
    dplyr::summarise(Count = dplyr::n(), .groups = "drop")

  plot_data <- dplyr::left_join(all_combos, counts_df, by = c("Program", "Remarks"))
  plot_data$Count[is.na(plot_data$Count)] <- 0L
  plot_data$Remarks <- factor(plot_data$Remarks, levels = c("Passed", "Failed"))

  max_y <- max(plot_data$Count, 1L)

  ggplot(plot_data, aes(x = Program, y = Count, fill = Remarks)) +
    geom_col(position = position_dodge(width = 0.75), width = 0.65, color = "white") +
    geom_text(
      aes(label = Count),
      position = position_dodge(width = 0.75),
      vjust = -0.45,
      fontface = "bold",
      size = 4
    ) +
    scale_fill_manual(values = c("Passed" = "#2E8B57", "Failed" = "#D9534F")) +
    scale_y_continuous(
      breaks = seq(0, max_y + 1, by = max(1, ceiling((max_y + 1) / 8))),
      expand = expansion(mult = c(0, 0.18))
    ) +
    labs(
      title    = "Student Academic Outcomes: Passed vs. Failed by Program",
      subtitle = sprintf("Grouped comparison across %d total student record(s)", nrow(df)),
      x        = "Degree Program",
      y        = "Number of Students",
      fill     = "Academic Status",
      caption  = "Passing Standard: Final Average >= 75.00"
    ) +
    theme_minimal(base_size = 12) +
    theme(
      plot.title       = element_text(face = "bold", size = 14, color = "#1B263B"),
      plot.subtitle    = element_text(size = 10.5, color = "#415A77"),
      axis.title       = element_text(face = "bold"),
      legend.position  = "top",
      panel.grid.minor = element_blank()
    )
}

# Plot 2: Scatter Plot with Regression Trendline (AttendanceRate vs. FinalAverage)
create_attendance_scatter_plot <- function(df) {
  df_plot <- df
  df_plot$Remarks <- factor(df_plot$Remarks, levels = c("Passed", "Failed"))

  has_variance <- nrow(df_plot) >= 2 &&
    !is.na(sd(df_plot$AttendanceRate)) && sd(df_plot$AttendanceRate) > 0 &&
    !is.na(sd(df_plot$FinalAverage)) && sd(df_plot$FinalAverage) > 0

  sub_text <- if (has_variance) {
    r_val <- cor(df_plot$AttendanceRate, df_plot$FinalAverage)
    sprintf("Linear regression trendline (y ~ x) | Pearson r = %.3f (n = %d)", r_val, nrow(df_plot))
  } else {
    sprintf("Sample size n = %d (encode varied attendance/grades for linear trendline)", nrow(df_plot))
  }

  p <- ggplot(df_plot, aes(x = AttendanceRate, y = FinalAverage)) +
    geom_hline(yintercept = 75.0, linetype = "dashed", color = "#D9534F", linewidth = 0.75) +
    annotate(
      "text",
      x = min(df_plot$AttendanceRate, na.rm = TRUE),
      y = 76.3,
      label = "Passing Threshold (75.0)",
      hjust = 0,
      size = 3.4,
      fontface = "italic",
      color = "#B52B27"
    )

  if (nrow(df_plot) >= 3 && !is.na(sd(df_plot$AttendanceRate)) && sd(df_plot$AttendanceRate) > 0) {
    p <- p + geom_smooth(
      method    = "lm",
      formula   = y ~ x,
      se        = TRUE,
      color     = "#1D3557",
      fill      = "#A8DADC",
      alpha     = 0.30,
      linewidth = 1.0
    )
  } else if (nrow(df_plot) == 2 && !is.na(sd(df_plot$AttendanceRate)) && sd(df_plot$AttendanceRate) > 0) {
    p <- p + geom_smooth(
      method    = "lm",
      formula   = y ~ x,
      se        = FALSE,
      color     = "#1D3557",
      linewidth = 1.0
    )
  }

  if (length(unique(df_plot$Program)) <= 6) {
    p <- p + geom_point(aes(color = Remarks, shape = Program), size = 3.6, alpha = 0.9)
  } else {
    p <- p + geom_point(aes(color = Remarks), size = 3.6, alpha = 0.9)
  }

  y_low <- max(0, min(df_plot$FinalAverage, 70) - 5)
  x_low <- max(0, min(df_plot$AttendanceRate) - 4)

  p +
    scale_color_manual(values = c("Passed" = "#2E8B57", "Failed" = "#D9534F"), drop = FALSE) +
    coord_cartesian(xlim = c(x_low, 100), ylim = c(y_low, 100)) +
    labs(
      title    = "Attendance Rate vs. Final Average Performance",
      subtitle = sub_text,
      x        = "Class Attendance Rate (%)",
      y        = "Computed Final Average",
      color    = "Remarks",
      shape    = "Program",
      caption  = "FinalAverage = (Midterm * 0.40) + (FinalExam * 0.60)"
    ) +
    theme_minimal(base_size = 12) +
    theme(
      plot.title       = element_text(face = "bold", size = 14, color = "#1B263B"),
      plot.subtitle    = element_text(size = 10.5, color = "#415A77"),
      axis.title       = element_text(face = "bold"),
      legend.position  = "top",
      panel.grid.minor = element_blank()
    )
}

# Interactive Visualization Runner & PNG Exporter
generate_visualizations <- function(df) {
  if (nrow(df) == 0) {
    cat("\n  [Notice] Cannot generate ggplot2 charts on an empty dataset (0 records).\n")
    return(invisible(NULL))
  }

  file_bar     <- "plot1_passed_vs_failed_by_program.png"
  file_scatter <- "plot2_attendance_vs_final_average.png"

  p1 <- create_pass_fail_bar_chart(df)
  p2 <- create_attendance_scatter_plot(df)

  ggsave(filename = file_bar, plot = p1, width = 8, height = 5.5, dpi = 300, bg = "white")
  ggsave(filename = file_scatter, plot = p2, width = 8, height = 5.5, dpi = 300, bg = "white")

  cat("\n--- [GGPLOT2 DATA VISUALIZATION MODULE] ---\n")
  print(p1)
  cat(sprintf("  [Displayed & Saved] Plot 1 -> '%s'\n", file_bar))

  invisible(readline("  Press [Enter] to render Plot 2 (Attendance vs. Final Average Scatter Plot)... "))

  print(p2)
  cat(sprintf("  [Displayed & Saved] Plot 2 -> '%s'\n", file_scatter))
}
