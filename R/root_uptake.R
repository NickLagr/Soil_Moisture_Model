# root_uptake.R ----------------------------------------------------------
# Takes the total transpiration and decides how much water the roots take
# from each layer.

#' Root uptake per layer for one hour
#' @param transpiration total transpiration this hour, mm h-1 (from calc_evapotranspiration)
#' @param storage water stored per layer, mm
#' @param parameters list from parameters.R
#' @param settings list from settings.R
#' @return vector with one value per layer, mm h-1 (sum = water actually taken up)
calc_root_uptake <- function(transpiration, storage, parameters, settings) {
  stop("calc_root_uptake() is not implemented yet")
}
