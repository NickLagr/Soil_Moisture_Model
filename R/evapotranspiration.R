# evapotranspiration.R ---------------------------------------------------
# Splits the water leaving the system (from latent heat) into evaporation
# (top layer only) and transpiration (by the plants).

#' Evaporation and transpiration for one hour
#' @param latent_heat latent heat flux this hour, W m-2
#' @param storage water stored per layer, mm
#' @param parameters list from parameters.R
#' @param settings list from settings.R
#' @return list(evaporation = mm h-1 from layer 1, transpiration = mm h-1 in total)
calc_evapotranspiration <- function(latent_heat, storage, parameters, settings) {
  stop("calc_evapotranspiration() is not implemented yet")
}
