# infiltration.R ---------------------------------------------------------
# Water entering the top layer, and runoff of the water that cannot enter.

#' Infiltration and runoff for one hour
#' @param precipitation precipitation this hour, mm h-1
#' @param storage water stored per layer, mm (vector, layer 1 = top)
#' @param parameters list from parameters.R
#' @param settings list from settings.R
#' @return list(infiltration = mm h-1 into layer 1, runoff = mm h-1)
calc_infiltration <- function(precipitation, storage, parameters, settings) {
  stop("calc_infiltration() is not implemented yet")
}
