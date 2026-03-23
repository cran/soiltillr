#' Validate Tillage or Erosion Input Data
#'
#' Checks a data frame for common issues before passing it to analysis
#' functions: missing columns, missing values, negative depths, and
#' non-positive years.
#'
#' @param data A data frame containing tillage or erosion data.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param value_col Character string. Name of the numeric measurement column
#'   (depth, soil loss, etc.).
#'
#' @return A list with components:
#'   \item{valid}{Logical. \code{TRUE} if data passed all checks.}
#'   \item{issues}{Character vector of critical issues found.}
#'   \item{warnings}{Character vector of non-critical warnings.}
#'
#' @export
#' @examples
#' data(tillage_operations)
#' result <- validate_soil_data(tillage_operations, "year", "field_id", "depth_cm")
#' print(result$valid)
#' print(result$warnings)
validate_soil_data <- function(data, year_col, field_col, value_col) {

  issues   <- character(0)
  warnings <- character(0)

  # Must be a data frame
  if (!is.data.frame(data)) {
    issues <- c(issues, "Input is not a data frame")
    return(list(valid = FALSE, issues = issues, warnings = warnings))
  }

  # Must have rows
  if (nrow(data) == 0) {
    issues <- c(issues, "Data frame has no rows")
    return(list(valid = FALSE, issues = issues, warnings = warnings))
  }

  # Required columns must exist
  for (col in c(year_col, field_col, value_col)) {
    if (!col %in% names(data)) {
      issues <- c(issues, paste("Column", col, "not found in data"))
    }
  }

  if (length(issues) > 0) {
    return(list(valid = FALSE, issues = issues, warnings = warnings))
  }

  # No missing values in key columns
  if (any(is.na(data[[year_col]]))) {
    issues <- c(issues, paste("Missing values found in", year_col))
  }
  if (any(is.na(data[[field_col]]))) {
    issues <- c(issues, paste("Missing values found in", field_col))
  }
  if (any(is.na(data[[value_col]]))) {
    warnings <- c(warnings, paste("Missing values found in", value_col,
                                  "- these rows will be excluded"))
  }

  # No negative values
  vals <- data[[value_col]][!is.na(data[[value_col]])]
  if (any(vals < 0)) {
    issues <- c(issues, paste("Negative values found in", value_col))
  }

  # Year must be plausible
  years <- data[[year_col]][!is.na(data[[year_col]])]
  if (any(years < 1900 | years > 2100)) {
    warnings <- c(warnings, "Some year values appear outside 1900-2100 range")
  }

  # Warn if only one year
  if (length(unique(years)) < 2) {
    warnings <- c(warnings, "Only one year present - trend analysis requires >= 2 years")
  }

  # Warn if only one field
  if (length(unique(data[[field_col]])) < 2) {
    warnings <- c(warnings, "Only one field present - comparison functions require >= 2 fields")
  }

  list(
    valid    = length(issues) == 0,
    issues   = issues,
    warnings = warnings
  )
}
