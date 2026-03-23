\docType{data}
\name{erosion_profile}
\alias{erosion_profile}
\title{Soil Erosion Profile Dataset}
\usage{
data(erosion_profile)
}
\format{
A data frame with 12 rows and 8 columns:
\describe{
  \item{year}{integer. Calendar year of measurement.}
  \item{field_id}{character. Field identifier: \code{"Field_A"} or \code{"Field_B"}.}
  \item{erosion_depth_mm}{numeric. Annual soil erosion depth in millimetres.}
  \item{soil_loss_t_ha}{numeric. Annual soil loss in tonnes per hectare.}
  \item{bulk_density_g_cm3}{numeric. Topsoil bulk density in g/cm\eqn{^3}.}
  \item{organic_matter_pct}{numeric. Topsoil organic matter content as percentage by weight.}
  \item{rainfall_mm}{numeric. Annual rainfall in millimetres.}
  \item{slope_pct}{numeric. Field slope as percentage. Fixed at 4.5\% for Field_A and 2.8\% for Field_B.}
}
}
\source{
Hypothetical data generated for package illustration purposes.
}
\description{
Hypothetical annual soil erosion measurements for two agricultural fields
(Field_A and Field_B) over six years (2018--2023), including erosion depth,
soil loss, bulk density, organic matter, rainfall, and slope.
}
\details{
Field_A shows declining erosion depth and soil loss as tillage management
shifts from conventional to conservation practices over the study period.
Bulk density initially increases due to deep plowing compaction, then
decreases as conservation tillage improves soil structure. Organic matter
follows an inverse pattern, declining under intensive tillage and recovering
under conservation management.

Field_B maintains consistently lower erosion and higher organic matter
throughout, demonstrating the long-term benefit of reduced tillage.

This dataset is designed for use with \code{track_erosion_depth()},
\code{detect_compaction()}, \code{estimate_soil_loss()}, and
\code{plot_erosion_trend()}.
}
\references{
Lal, R. (2001). Soil degradation by erosion.
\emph{Land Degradation and Development}, 12(6), 519--539.
\doi{10.1002/ldr.472}
}
\examples{
data(erosion_profile)

# View structure
str(erosion_profile)

# Track erosion depth over years
result <- track_erosion_depth(erosion_profile, "year", "field_id",
                              "erosion_depth_mm")
print(result)
}
\keyword{datasets}
