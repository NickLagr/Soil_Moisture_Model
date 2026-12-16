# water_movement.R -------------------------------------------------------
# Vertical water flux between the layers and drainage at the bottom.
# settings$water_movement chooses the approach: "bucket" (start) or "darcy" (later).
#
# Rules (agreed):
# - Every approach RETURNS FLUXES, never updated storage. main.R applies them.
#   This keeps the interface the same when we switch from bucket to Darcy.
# - The returned flux is the mean over the hour in mm h-1, even if the
#   approach uses sub-steps (settings$n_substeps) internally.

#' Water movement for one hour
#' @param storage water stored per layer, mm (after infiltration, evaporation and root uptake)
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

# Bucket model: water moves down once a layer is above field capacity.
# Cascade from top to bottom, layer by layer: what spills out of layer i is
# added to layer i + 1 before layer i + 1 is checked, so water can pass through
# several layers within one hour. Work on a local copy of storage inside this
# function and return only the fluxes (all >= 0, the bucket never moves water up).
water_movement_bucket <- function(storage, parameters, settings) {
  stop("water_movement_bucket() is not implemented yet")
}

# Darcy-based flux between layers (later upgrade).
# Unlike the bucket cascade, all boundary fluxes are calculated at the same
# time from the same state (up or down), repeated settings$n_substeps times
# within the hour; return the mean flux per boundary in mm h-1.
water_movement_darcy <- function(storage, parameters, settings) {
  stop("water_movement_darcy() is not implemented yet")
}
