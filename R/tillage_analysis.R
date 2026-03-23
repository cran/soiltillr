# Suppress R CMD check notes for ggplot2 aes variables
utils::globalVariables(c("mean_depth", "n_operations", "total_depth",
                         "operation", "depth_cm", "field_id", "year"))

#' Summarise Tillage Operations by Year and Field
#'
#' Computes year-wise summary statistics of tillage depth and operation
#' frequency for each field, including mean depth, maximum depth, total
#' operations, and dominant operation type.
#'
#' @param data A data frame containing tillage operation records.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param depth_col Character string. Name of the tillage depth column (cm).
#' @param op_col Optional character string. Name of the operation type column.
#'   If provided, the dominant operation per year-field is included in output.
#' @param validate Logical. Whether to validate inputs before analysis
#'   (default: \code{TRUE}).
#'
#' @return A data frame with one row per year-field combination containing:
#'   \item{year}{Year of tillage operations.}
#'   \item{field_id}{Field identifier.}
#'   \item{n_operations}{Number of tillage operations performed.}
#'   \item{mean_depth_cm}{Mean tillage depth (cm).}
#'   \item{max_depth_cm}{Maximum tillage depth (cm).}
#'   \item{total_depth_cm}{Cumulative tillage depth (cm).}
#'   \item{dominant_operation}{Most frequent operation type (if op_col provided).}
#'
#' @importFrom dplyr group_by summarise arrange n
#' @export
#' @examples
#' data(tillage_operations)
#' result <- summarise_tillage(tillage_operations, "year", "field_id",
#'                             "depth_cm", op_col = "operation")
#' print(result)
summarise_tillage <- function(data, year_col, field_col, depth_col,
                              op_col = NULL, validate = TRUE) {

  if (validate) {
    chk <- validate_soil_data(data, year_col, field_col, depth_col)
    if (!chk$valid) {
      stop("Data validation failed:\n", paste(chk$issues, collapse = "\n"))
    }
    if (length(chk$warnings) > 0) {
      message(paste(chk$warnings, collapse = "\n"))
    }
  }

  # Remove NA depths before summarising
  data <- data[!is.na(data[[depth_col]]), ]

  years  <- sort(unique(data[[year_col]]))
  fields <- sort(unique(data[[field_col]]))

  results <- list()

  for (yr in years) {
    for (fld in fields) {
      sub <- data[data[[year_col]] == yr & data[[field_col]] == fld, ]
      if (nrow(sub) == 0) next

      depths <- sub[[depth_col]]

      row <- data.frame(
        year           = yr,
        field_id       = fld,
        n_operations   = nrow(sub),
        mean_depth_cm  = round(mean(depths), 2),
        max_depth_cm   = max(depths),
        total_depth_cm = sum(depths),
        stringsAsFactors = FALSE
      )

      if (!is.null(op_col) && op_col %in% names(sub)) {
        ops <- sub[[op_col]]
        row$dominant_operation <- names(sort(table(ops), decreasing = TRUE))[1]
      }

      results[[length(results) + 1]] <- row
    }
  }

  if (length(results) == 0) {
    warning("No data found for any year-field combination")
    return(NULL)
  }

  out <- do.call(rbind, results)
  rownames(out) <- NULL
  out
}


#' Calculate Year-wise Tillage Depth Trend
#'
#' Computes the annual mean tillage depth per field and calculates the
#' year-on-year change, helping identify whether tillage intensity is
#' increasing, decreasing, or stable over time.
#'
#' @param data A data frame containing tillage operation records.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param depth_col Character string. Name of the tillage depth column (cm).
#' @param validate Logical. Whether to validate inputs (default: \code{TRUE}).
#'
#' @return A data frame with columns:
#'   \item{year}{Year.}
#'   \item{field_id}{Field identifier.}
#'   \item{mean_depth_cm}{Mean tillage depth for that year (cm).}
#'   \item{depth_change_cm}{Change in mean depth from previous year (cm).
#'     \code{NA} for the first year of each field.}
#'   \item{trend}{Direction of change: \code{"decreasing"},
#'     \code{"increasing"}, \code{"stable"}, or \code{"baseline"}.}
#'
#' @export
#' @examples
#' data(tillage_operations)
#' trend <- tillage_depth_trend(tillage_operations, "year", "field_id", "depth_cm")
#' print(trend)
tillage_depth_trend <- function(data, year_col, field_col, depth_col,
                                validate = TRUE) {

  if (validate) {
    chk <- validate_soil_data(data, year_col, field_col, depth_col)
    if (!chk$valid) {
      stop("Data validation failed:\n", paste(chk$issues, collapse = "\n"))
    }
  }

  data   <- data[!is.na(data[[depth_col]]), ]
  fields <- sort(unique(data[[field_col]]))
  results <- list()

  for (fld in fields) {
    sub   <- data[data[[field_col]] == fld, ]
    years <- sort(unique(sub[[year_col]]))

    for (i in seq_along(years)) {
      yr    <- years[i]
      ysub  <- sub[sub[[year_col]] == yr, ]
      mdepth <- round(mean(ysub[[depth_col]], na.rm = TRUE), 2)

      if (i == 1) {
        chng  <- NA_real_
        trend <- "baseline"
      } else {
        prev_sub   <- sub[sub[[year_col]] == years[i - 1], ]
        prev_depth <- mean(prev_sub[[depth_col]], na.rm = TRUE)
        chng  <- round(mdepth - prev_depth, 2)
        trend <- if (chng < -0.5) "decreasing" else if (chng > 0.5) "increasing" else "stable"
      }

      results[[length(results) + 1]] <- data.frame(
        year            = yr,
        field_id        = fld,
        mean_depth_cm   = mdepth,
        depth_change_cm = chng,
        trend           = trend,
        stringsAsFactors = FALSE
      )
    }
  }

  out <- do.call(rbind, results)
  rownames(out) <- NULL
  out
}


#' Detect Soil Compaction from Tillage Records
#'
#' Identifies years where tillage practices are likely to cause or worsen
#' soil compaction based on tillage depth, frequency, and operation type.
#' Deep primary tillage (moldboard plowing) followed by shallow secondary
#' tillage creates a compaction layer (plow pan) just below tillage depth.
#'
#' @param data A data frame containing tillage operation records.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param depth_col Character string. Name of the tillage depth column (cm).
#' @param op_col Optional character string. Name of the operation type column.
#' @param compaction_threshold_cm Numeric. Depth threshold (cm) above which
#'   tillage is considered to risk creating a plow pan (default: 20).
#'
#' @return A data frame with columns:
#'   \item{year}{Year.}
#'   \item{field_id}{Field identifier.}
#'   \item{mean_depth_cm}{Mean tillage depth (cm).}
#'   \item{compaction_risk}{Risk level: \code{"high"}, \code{"moderate"},
#'     or \code{"low"}.}
#'   \item{plow_pan_depth_cm}{Estimated plow pan depth (cm): just below
#'     mean tillage depth.}
#'
#' @export
#' @examples
#' data(tillage_operations)
#' risk <- detect_compaction(tillage_operations, "year", "field_id",
#'                           "depth_cm", op_col = "operation")
#' print(risk)
detect_compaction <- function(data, year_col, field_col, depth_col,
                              op_col = NULL,
                              compaction_threshold_cm = 20) {

  # Validate once here; pass validate = FALSE to avoid duplicate warnings
  # from the internal summarise_tillage call
  chk <- validate_soil_data(data, year_col, field_col, depth_col)
  if (!chk$valid) {
    stop("Data validation failed:\n", paste(chk$issues, collapse = "\n"))
  }
  if (length(chk$warnings) > 0) {
    message(paste(chk$warnings, collapse = "\n"))
  }

  summary_df <- summarise_tillage(data, year_col, field_col, depth_col,
                                  op_col = op_col, validate = FALSE)

  summary_df$compaction_risk <- ifelse(
    summary_df$mean_depth_cm >= compaction_threshold_cm, "high",
    ifelse(summary_df$mean_depth_cm >= compaction_threshold_cm * 0.7,
           "moderate", "low")
  )

  summary_df$plow_pan_depth_cm <- ifelse(
    summary_df$compaction_risk != "low",
    round(summary_df$mean_depth_cm + 2, 1),
    NA_real_
  )

  out <- summary_df[, c("year", "field_id", "mean_depth_cm",
                        "compaction_risk", "plow_pan_depth_cm")]
  rownames(out) <- NULL
  out
}
