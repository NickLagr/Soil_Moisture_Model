# heat.R -----------------------------------------------------------------
# Simple soil temperature model. Wet soil stores and conducts heat
# differently, so the current water content is an input.

#' Soil temperature after one hour
#' @param temperature soil temperature per layer, °C
#' @param storage water stored per layer, mm (after this hour's water update)
#' @param radiation radiation this hour, W m-2
#' @param parameters list from parameters.R
#' @param settings list from settings.R
#' @return vector with the new soil temperature per layer, °C
calc_soil_temperature <- function(temperature, storage, radiation, parameters, settings) {
  stop("calc_soil_temperature() is not implemented yet")
}
