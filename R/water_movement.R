# water_movement.R -------------------------------------------------------
# Vertical water flux between the layers and drainage at the bottom.
# settings$water_movement chooses the approach: "bucket" (start) or "darcy" (later).

#' Water movement for one hour
#' @param storage water stored per layer, mm
#' @param parameters list from parameters.R
#' @param settings list from settings.R
#' @return vector of length n_layers, mm h-1: element i is the flux from layer i
#'   down to layer i + 1 (negative = upward); the last element is drainage out
#'   of the bottom of the column
calc_water_movement <- function(storage, parameters, settings) {
  switch(settings$water_movement,
    bucket = water_movement_bucket(storage, parameters, settings),
    darcy  = water_movement_darcy(storage, parameters, settings),
    stop("unknown water_movement approach: ", settings$water_movement)
  )
}

# bucket model: water moves down once a layer is above field capacity
water_movement_bucket <- function(storage, parameters, settings) {
  stop("water_movement_bucket() is not implemented yet")
}

# Darcy-based flux between layers (later upgrade)
water_movement_darcy <- function(storage, parameters, settings) {
  stop("water_movement_darcy() is not implemented yet")
}
