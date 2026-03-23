# Suppress R CMD check notes
utils::globalVariables(c("erosion_depth_mm", "soil_loss_t_ha",
                         "organic_matter_pct", "bulk_density_g_cm3",
                         "year", "field_id", "change_mm", "cumulative_loss_mm"))

#' Track Erosion Depth Over Years
#'
#' Computes year-on-year change in erosion depth for each field and
#' calculates cumulative erosion since the first recorded year.
#'
#' @param data A data frame containing annual erosion measurements.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param erosion_col Character string. Name of the erosion depth column (mm).
#' @param validate Logical. Whether to validate inputs (default: \code{TRUE}).
#'
#' @return A data frame with columns:
#'   \describe{
#'     \item{year}{Year.}
#'     \item{field_id}{Field identifier.}
#'     \item{erosion_depth_mm}{Annual erosion depth (mm).}
#'     \item{change_mm}{Year-on-year change in erosion depth (mm).
#'       \code{NA} for the first year of each field.}
#'     \item{cumulative_loss_mm}{Cumulative erosion depth since first year (mm).}
#'     \item{trend}{Direction: \code{"improving"}, \code{"worsening"},
#'       \code{"stable"}, or \code{"baseline"}.}
#'   }
#'
#' @export
#' @examples
#' data(erosion_profile)
#' result <- track_erosion_depth(erosion_profile, "year", "field_id",
#'                               "erosion_depth_mm")
#' print(result)
track_erosion_depth <- function(data, year_col, field_col, erosion_col,
                                validate = TRUE) {

  if (validate) {
    chk <- validate_soil_data(data, year_col, field_col, erosion_col)
    if (!chk$valid) {
      stop("Data validation failed:\n", paste(chk$issues, collapse = "\n"))
    }
    if (length(chk$warnings) > 0) {
      warning(paste(chk$warnings, collapse = "\n"))
    }
  }

  fields  <- sort(unique(data[[field_col]]))
  results <- list()

  for (fld in fields) {
    sub   <- data[data[[field_col]] == fld, ]
    sub   <- sub[order(sub[[year_col]]), ]
    years <- sub[[year_col]]
    vals  <- sub[[erosion_col]]
    cumul <- cumsum(vals)

    for (i in seq_along(years)) {
      if (i == 1) {
        chng  <- NA_real_
        trend <- "baseline"
      } else {
        chng  <- round(vals[i] - vals[i - 1], 3)
        trend <- if (chng < -0.1) "improving" else if (chng > 0.1) "worsening" else "stable"
      }

      results[[length(results) + 1]] <- data.frame(
        year               = years[i],
        field_id           = fld,
        erosion_depth_mm   = vals[i],
        change_mm          = chng,
        cumulative_loss_mm = round(cumul[i], 2),
        trend              = trend,
        stringsAsFactors   = FALSE
      )
    }
  }

  out <- do.call(rbind, results)
  rownames(out) <- NULL
  out
}


#' Estimate Annual Soil Loss
#'
#' Estimates annual soil loss in tonnes per hectare using a simplified
#' approach based on erosion depth, bulk density, and field slope.
#' If \code{soil_loss_col} is already present in the data, it is returned
#' directly with a comparison to the estimated value.
#'
#' @param data A data frame containing annual erosion and soil measurements.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param erosion_col Character string. Name of erosion depth column (mm).
#' @param bulk_density_col Character string. Name of bulk density column
#'   (g/cm\eqn{^3}). Default bulk density of 1.35 g/cm\eqn{^3} used if
#'   column not found.
#' @param slope_col Optional character string. Name of slope column
#'   (percent). Used as a weighting factor.
#'
#' @return A data frame with columns:
#'   \describe{
#'     \item{year}{Year.}
#'     \item{field_id}{Field identifier.}
#'     \item{erosion_depth_mm}{Measured erosion depth (mm).}
#'     \item{estimated_loss_t_ha}{Estimated soil loss (t/ha).}
#'     \item{loss_category}{Category: \code{"tolerable"} (< 5 t/ha/yr),
#'       \code{"moderate"} (5--10), \code{"severe"} (10--20),
#'       or \code{"very severe"} (> 20).}
#'   }
#'
#' @details
#' Soil loss is estimated as:
#' \deqn{SL = (erosion\_depth\_mm / 1000) \times bulk\_density \times 10000}
#' where 10000 converts from m\eqn{^3}/m\eqn{^2} to t/ha assuming
#' bulk density in g/cm\eqn{^3} equals t/m\eqn{^3}.
#' A slope correction factor of \eqn{1 + slope\% / 100} is applied when
#' slope data are available.
#'
#' @export
#' @examples
#' data(erosion_profile)
#' loss <- estimate_soil_loss(erosion_profile, "year", "field_id",
#'                            "erosion_depth_mm", "bulk_density_g_cm3",
#'                            slope_col = "slope_pct")
#' print(loss)
estimate_soil_loss <- function(data, year_col, field_col, erosion_col,
                               bulk_density_col, slope_col = NULL) {

  chk <- validate_soil_data(data, year_col, field_col, erosion_col)
  if (!chk$valid) {
    stop("Data validation failed:\n", paste(chk$issues, collapse = "\n"))
  }

  # Default bulk density if column missing
  if (!bulk_density_col %in% names(data)) {
    warning("bulk_density_col not found -- using default 1.35 g/cm^3")
    data$bd_use <- 1.35
    bulk_density_col <- "bd_use"
  }

  slope_factor <- if (!is.null(slope_col) && slope_col %in% names(data)) {
    1 + data[[slope_col]] / 100
  } else {
    rep(1, nrow(data))
  }

  data$estimated_loss_t_ha <- round(
    (data[[erosion_col]] / 1000) * data[[bulk_density_col]] * 10000 * slope_factor,
    2
  )

  data$loss_category <- cut(
    data$estimated_loss_t_ha,
    breaks = c(-Inf, 5, 10, 20, Inf),
    labels = c("tolerable", "moderate", "severe", "very severe"),
    right  = FALSE
  )

  out <- data[, c(year_col, field_col, erosion_col,
                  "estimated_loss_t_ha", "loss_category")]
  names(out)[1:3] <- c("year", "field_id", "erosion_depth_mm")
  rownames(out) <- NULL
  out
}


#' Compare Erosion and Organic Matter Between Fields
#'
#' Produces a year-by-year side-by-side comparison of erosion depth and
#' organic matter content between two or more fields, showing absolute
#' differences and relative change.
#'
#' @param data A data frame containing annual erosion and soil measurements.
#' @param year_col Character string. Name of the year column.
#' @param field_col Character string. Name of the field identifier column.
#' @param erosion_col Character string. Name of the erosion depth column (mm).
#' @param om_col Character string. Name of the organic matter column
#'   (percent).
#'
#' @return A data frame with one row per year containing erosion and organic
#'   matter values for each field as separate columns, plus difference columns.
#'
#' @export
#' @examples
#' data(erosion_profile)
#' comparison <- compare_fields(erosion_profile, "year", "field_id",
#'                              "erosion_depth_mm", "organic_matter_pct")
#' print(comparison)
compare_fields <- function(data, year_col, field_col, erosion_col, om_col) {

  chk <- validate_soil_data(data, year_col, field_col, erosion_col)
  if (!chk$valid) {
    stop("Data validation failed:\n", paste(chk$issues, collapse = "\n"))
  }

  fields <- sort(unique(data[[field_col]]))
  years  <- sort(unique(data[[year_col]]))

  if (length(fields) < 2) {
    stop("At least two fields are required for comparison")
  }

  results <- list()

  for (yr in years) {
    row <- data.frame(year = yr, stringsAsFactors = FALSE)

    for (fld in fields) {
      sub <- data[data[[year_col]] == yr & data[[field_col]] == fld, ]
      if (nrow(sub) == 0) next

      safe_name <- gsub("[^A-Za-z0-9]", "_", fld)
      row[[paste0("erosion_", safe_name, "_mm")]] <- sub[[erosion_col]]
      if (om_col %in% names(data)) {
        row[[paste0("om_", safe_name, "_pct")]] <- sub[[om_col]]
      }
    }

    # Difference between first two fields
    e_cols <- grep("^erosion_", names(row), value = TRUE)
    if (length(e_cols) >= 2) {
      row$erosion_diff_mm <- round(row[[e_cols[1]]] - row[[e_cols[2]]], 3)
    }
    if (om_col %in% names(data)) {
      o_cols <- grep("^om_", names(row), value = TRUE)
      if (length(o_cols) >= 2) {
        row$om_diff_pct <- round(row[[o_cols[1]]] - row[[o_cols[2]]], 2)
      }
    }

    results[[length(results) + 1]] <- row
  }

  out <- do.call(rbind, results)
  rownames(out) <- NULL
  out
}
