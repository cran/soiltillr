#' soiltillr: Analyse Soil Tillage Depth and Erosion Over Time
#'
#' Provides tools to record, validate, and analyse soil tillage depth and
#' erosion across years and field treatments. Includes functions for year-wise
#' tillage operation summaries, erosion depth tracking, compaction detection,
#' soil loss estimation, and visualisation of temporal changes in tillage and
#' erosion profiles.
#'
#' @section Validation:
#' \describe{
#'   \item{\code{\link{validate_soil_data}}}{
#'     Checks a data frame for missing columns, negative values, empty rows,
#'     and implausible year values before any analysis.
#'   }
#' }
#'
#' @section Tillage analysis:
#' \describe{
#'   \item{\code{\link{summarise_tillage}}}{
#'     Year x field summary: n_operations, mean/max/total depth, dominant
#'     operation type.
#'   }
#'   \item{\code{\link{tillage_depth_trend}}}{
#'     Year-on-year change in mean tillage depth per field; classifies each
#'     year as \code{"baseline"}, \code{"increasing"}, \code{"decreasing"},
#'     or \code{"stable"}.
#'   }
#'   \item{\code{\link{detect_compaction}}}{
#'     Compaction risk (\code{"high"}, \code{"moderate"}, \code{"low"}) and
#'     estimated plow pan depth from tillage records.
#'   }
#' }
#'
#' @section Erosion analysis:
#' \describe{
#'   \item{\code{\link{track_erosion_depth}}}{
#'     Annual erosion depth, year-on-year change, cumulative loss, and
#'     trend direction per field.
#'   }
#'   \item{\code{\link{estimate_soil_loss}}}{
#'     Mass-balance soil loss estimate (t/ha) using erosion depth, bulk
#'     density, and an optional McCool LS slope correction.
#'   }
#'   \item{\code{\link{compare_fields}}}{
#'     Wide-format year-by-year comparison of erosion depth and organic
#'     matter between two or more fields.
#'   }
#' }
#'
#' @section Visualisation:
#' \describe{
#'   \item{\code{\link{plot_tillage_timeline}}}{
#'     Line plot of mean annual tillage depth by field.
#'   }
#'   \item{\code{\link{plot_erosion_trend}}}{
#'     Line plot of annual erosion depth; optional cumulative panel.
#'   }
#'   \item{\code{\link{plot_om_trend}}}{
#'     Soil organic matter (\%) trend with a 3.5\% reference line.
#'   }
#'   \item{\code{\link{plot_tillage_erosion}}}{
#'     Dual-panel figure comparing tillage depth and erosion depth.
#'   }
#' }
#'
#' @section Built-in datasets:
#' \describe{
#'   \item{\code{\link{tillage_operations}}}{
#'     20-row hypothetical tillage records for Field_A and Field_B
#'     (2018--2023).
#'   }
#'   \item{\code{\link{erosion_profile}}}{
#'     12-row hypothetical annual erosion and soil health measurements for
#'     the same fields.
#'   }
#' }
#'
#' @references
#' Lal, R. (2001). Soil degradation by erosion.
#' \emph{Land Degradation and Development}, 12(6), 519--539.
#' \doi{10.1002/ldr.472}
#'
#' McCool, D. K., Brown, L. C., Foster, G. R., Mutchler, C. K., & Meyer,
#' L. D. (1987). Revised slope steepness factor for the Universal Soil Loss
#' Equation. \emph{Transactions of the ASAE}, 30(5), 1387--1396.
#' \doi{10.13031/2013.30576}
#'
#' Renard, K. G., Foster, G. R., Weesies, G. A., McCool, D. K., & Yoder,
#' D. C. (1997). \emph{Predicting Soil Erosion by Water: A Guide to
#' Conservation Planning with the Revised Universal Soil Loss Equation
#' (RUSLE)}. USDA Agriculture Handbook No. 703.
#' \url{https://ntrl.ntis.gov/NTRL/dashboard/searchResults/titleDetail/PB97153704.xhtml}
#'
#' @author Sadikul Islam \email{sadikul.islamiasri@@gmail.com}
#'   (ORCID: 0000-0003-2924-7122)
#'
#' @docType package
#' @name soiltillr-package
#' @aliases soiltillr
"_PACKAGE"
