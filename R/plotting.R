# Suppress R CMD check notes for ggplot2 aes variables
utils::globalVariables(c("year", "field_id", "mean_depth_cm", "erosion_depth_mm",
                         "cumulative_loss_mm", "organic_matter_pct",
                         "compaction_risk", "trend", "soil_loss_t_ha",
                         "value", "metric"))

#' Plot Tillage Depth Timeline
#'
#' Creates a line plot showing mean annual tillage depth over time for each
#' field, making it easy to identify shifts toward conservation tillage.
#'
#' @param data A data frame containing tillage operation records.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param depth_col Character string. Name of the tillage depth column (cm).
#' @param op_col Optional character string. Name of the operation type column.
#' @param title Optional character string. Plot title.
#'
#' @return A ggplot2 object.
#'
#' @importFrom ggplot2 ggplot aes geom_line geom_point labs theme_minimal
#'   scale_color_manual theme
#' @export
#' @examples
#' data(tillage_operations)
#' \donttest{
#' plot_tillage_timeline(tillage_operations, "year", "field_id", "depth_cm")
#' }
plot_tillage_timeline <- function(data, year_col, field_col, depth_col,
                                  op_col = NULL, title = NULL) {

  summary_df <- summarise_tillage(data, year_col, field_col, depth_col,
                                  op_col = op_col, validate = TRUE)

  plot_data <- data.frame(
    year         = summary_df$year,
    field_id     = summary_df$field_id,
    mean_depth_cm = summary_df$mean_depth_cm
  )

  p <- ggplot2::ggplot(plot_data,
         ggplot2::aes(x = year, y = mean_depth_cm,
                      color = field_id, group = field_id)) +
    ggplot2::geom_line(linewidth = 1.1) +
    ggplot2::geom_point(size = 3) +
    ggplot2::labs(
      x     = "Year",
      y     = "Mean Tillage Depth (cm)",
      color = "Field",
      title = if (!is.null(title)) title else "Annual Tillage Depth by Field"
    ) +
    ggplot2::theme_minimal() +
    ggplot2::theme(legend.position = "bottom")

  p
}


#' Plot Erosion Depth Trend
#'
#' Creates a line plot of annual erosion depth over time for each field,
#' with an optional panel showing cumulative erosion loss.
#'
#' @param data A data frame containing annual erosion measurements.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param erosion_col Character string. Name of the erosion depth column (mm).
#' @param show_cumulative Logical. Whether to add a second panel showing
#'   cumulative erosion (default: \code{FALSE}).
#' @param title Optional character string. Plot title.
#'
#' @return A ggplot2 object.
#'
#' @importFrom ggplot2 ggplot aes geom_line geom_point geom_area labs
#'   theme_minimal facet_wrap
#' @export
#' @examples
#' data(erosion_profile)
#' \donttest{
#' plot_erosion_trend(erosion_profile, "year", "field_id", "erosion_depth_mm")
#' }
plot_erosion_trend <- function(data, year_col, field_col, erosion_col,
                               show_cumulative = FALSE, title = NULL) {

  trend_df <- track_erosion_depth(data, year_col, field_col,
                                  erosion_col, validate = TRUE)

  if (show_cumulative) {
    # Long format for faceting
    plot_data <- rbind(
      data.frame(year = trend_df$year, field_id = trend_df$field_id,
                 value = trend_df$erosion_depth_mm,
                 metric = "Annual Erosion (mm)"),
      data.frame(year = trend_df$year, field_id = trend_df$field_id,
                 value = trend_df$cumulative_loss_mm,
                 metric = "Cumulative Loss (mm)")
    )

    p <- ggplot2::ggplot(plot_data,
           ggplot2::aes(x = year, y = value,
                        color = field_id, group = field_id)) +
      ggplot2::geom_line(linewidth = 1) +
      ggplot2::geom_point(size = 2.5) +
      ggplot2::facet_wrap(~ metric, scales = "free_y", ncol = 1) +
      ggplot2::labs(x = "Year", y = NULL, color = "Field",
                    title = if (!is.null(title)) title else
                      "Erosion Depth and Cumulative Loss by Field") +
      ggplot2::theme_minimal() +
      ggplot2::theme(legend.position = "bottom")

  } else {
    plot_data <- data.frame(
      year             = trend_df$year,
      field_id         = trend_df$field_id,
      erosion_depth_mm = trend_df$erosion_depth_mm
    )

    p <- ggplot2::ggplot(plot_data,
           ggplot2::aes(x = year, y = erosion_depth_mm,
                        color = field_id, group = field_id)) +
      ggplot2::geom_line(linewidth = 1.1) +
      ggplot2::geom_point(size = 3) +
      ggplot2::labs(
        x     = "Year",
        y     = "Erosion Depth (mm)",
        color = "Field",
        title = if (!is.null(title)) title else "Annual Erosion Depth by Field"
      ) +
      ggplot2::theme_minimal() +
      ggplot2::theme(legend.position = "bottom")
  }

  p
}


#' Plot Organic Matter Trend
#'
#' Creates a line plot showing organic matter content (percent) over years
#' for each field, illustrating the effect of tillage management on soil
#' health.
#'
#' @param data A data frame containing annual soil measurements.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param om_col Character string. Name of the organic matter column (percent).
#' @param title Optional character string. Plot title.
#'
#' @return A ggplot2 object.
#'
#' @importFrom ggplot2 ggplot aes geom_line geom_point geom_hline labs
#'   theme_minimal annotate
#' @export
#' @examples
#' data(erosion_profile)
#' \donttest{
#' plot_om_trend(erosion_profile, "year", "field_id", "organic_matter_pct")
#' }
plot_om_trend <- function(data, year_col, field_col, om_col, title = NULL) {

  chk <- validate_soil_data(data, year_col, field_col, om_col)
  if (!chk$valid) {
    stop("Data validation failed:\n", paste(chk$issues, collapse = "\n"))
  }

  plot_data <- data.frame(
    year               = data[[year_col]],
    field_id           = data[[field_col]],
    organic_matter_pct = data[[om_col]]
  )

  p <- ggplot2::ggplot(plot_data,
         ggplot2::aes(x = year, y = organic_matter_pct,
                      color = field_id, group = field_id)) +
    ggplot2::geom_line(linewidth = 1.1) +
    ggplot2::geom_point(size = 3) +
    ggplot2::geom_hline(yintercept = 3.5, linetype = "dashed",
                        color = "grey50", linewidth = 0.7) +
    ggplot2::labs(
      x        = "Year",
      y        = "Organic Matter (%)",
      color    = "Field",
      title    = if (!is.null(title)) title else "Soil Organic Matter Trend",
      subtitle = "Dashed line = 3.5% reference level"
    ) +
    ggplot2::theme_minimal() +
    ggplot2::theme(legend.position = "bottom")

  p
}


#' Plot Tillage vs Erosion Comparison
#'
#' Creates a dual-panel plot showing mean tillage depth alongside erosion
#' depth for each field over time, making the relationship between tillage
#' management and erosion outcomes visually clear.
#'
#' @param tillage_data A data frame containing tillage operation records.
#' @param erosion_data A data frame containing annual erosion measurements.
#' @param year_col Character string. Name of the year column (must exist in
#'   both data frames).
#' @param field_col Character string. Name of the field identifier column
#'   (must exist in both data frames).
#' @param depth_col Character string. Name of tillage depth column in
#'   \code{tillage_data}.
#' @param erosion_col Character string. Name of erosion depth column in
#'   \code{erosion_data}.
#' @param title Optional character string. Plot title.
#'
#' @return A ggplot2 object with two facet panels.
#'
#' @importFrom ggplot2 ggplot aes geom_line geom_point facet_wrap labs
#'   theme_minimal
#' @export
#' @examples
#' data(tillage_operations)
#' data(erosion_profile)
#' \donttest{
#' plot_tillage_erosion(tillage_operations, erosion_profile,
#'                      "year", "field_id", "depth_cm", "erosion_depth_mm")
#' }
plot_tillage_erosion <- function(tillage_data, erosion_data,
                                 year_col, field_col,
                                 depth_col, erosion_col,
                                 title = NULL) {

  till_sum <- summarise_tillage(tillage_data, year_col, field_col,
                                depth_col, validate = TRUE)

  till_long <- data.frame(
    year     = till_sum$year,
    field_id = till_sum$field_id,
    value    = till_sum$mean_depth_cm,
    metric   = "Mean Tillage Depth (cm)"
  )

  eros_long <- data.frame(
    year     = erosion_data[[year_col]],
    field_id = erosion_data[[field_col]],
    value    = erosion_data[[erosion_col]],
    metric   = "Erosion Depth (mm)"
  )

  plot_data <- rbind(till_long, eros_long)

  ggplot2::ggplot(plot_data,
    ggplot2::aes(x = year, y = value,
                 color = field_id, group = field_id)) +
    ggplot2::geom_line(linewidth = 1) +
    ggplot2::geom_point(size = 2.5) +
    ggplot2::facet_wrap(~ metric, scales = "free_y", ncol = 1) +
    ggplot2::labs(
      x     = "Year",
      y     = NULL,
      color = "Field",
      title = if (!is.null(title)) title else
        "Tillage Depth vs Erosion Depth Over Time"
    ) +
    ggplot2::theme_minimal() +
    ggplot2::theme(legend.position = "bottom")
}
