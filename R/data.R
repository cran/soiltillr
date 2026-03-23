#' Tillage Operations Dataset
#'
#' Hypothetical year-wise tillage operation records for two agricultural
#' fields (Field_A and Field_B) over six years (2018--2023). Field_A
#' transitions from conventional deep tillage to conservation tillage,
#' while Field_B follows a reduced tillage practice throughout.
#'
#' @format A data frame with 20 rows and 6 columns:
#' \describe{
#'   \item{year}{integer. Calendar year of the tillage operation.}
#'   \item{date}{Date. Exact date of the tillage operation.}
#'   \item{field_id}{character. Field identifier: \code{"Field_A"} or
#'     \code{"Field_B"}.}
#'   \item{operation}{character. Type of tillage operation. One of
#'     \code{"moldboard_plow"}, \code{"chisel_plow"}, \code{"disc_harrow"},
#'     \code{"conservation_till"}, or \code{"no_till"}.}
#'   \item{depth_cm}{numeric. Tillage depth in centimetres. Zero for
#'     no-till operations.}
#'   \item{speed_kmh}{numeric. Implement operating speed in km/hr.
#'     \code{NA} for no-till operations.}
#' }
#' @details
#' Field_A represents a field under conventional management that gradually
#' adopts conservation practices: starting with moldboard plowing at 30+ cm
#' depth and transitioning to conservation tillage and no-till by 2022--2023.
#' Field_B maintains reduced tillage (chisel plow and no-till) throughout
#' the study period, serving as a comparison treatment.
#'
#' This dataset is intended for use with \code{summarise_tillage()},
#' \code{tillage_depth_trend()}, and \code{plot_tillage_timeline()}.
#'
#' @source Hypothetical data generated for package illustration purposes.
#'
#' @examples
#' data(tillage_operations)
#'
#' # View structure
#' str(tillage_operations)
#'
#' # Summarise by year and field
#' result <- summarise_tillage(tillage_operations, "year", "field_id", "depth_cm")
#' print(result)
"tillage_operations"
