
# root_distribution.R ----------------------------------------------------
# Share of the fine roots in every soil layer.
#
# Equation of Gale & Grigal (1987): Y = 1 - beta^d
#   Y = share of all roots between the soil surface and depth d (0 to 1)
#   d = depth in cm
# The share of one layer is Y at its bottom minus Y at its top.
#
# Input:  layer_thickness = thickness of every layer in mm, layer 1 = top
#                           (settings$layer_thickness)
#         beta = shape of the root profile, between 0 and 1 (no unit);
#                a higher beta means more roots in deeper soil
# Output: vector with the share of the roots in every layer (no unit, sum = 1)
#
# Needs layer_depths() from R/soil_hydraulic_parameters.R.
#
# Assumption: the equation also gives some roots below the lowest layer (e.g. with three layers: 7 % below
# 36 cm for beta = 0.93). The model has no soil there, so this share is spread over
# the model layers in proportion to their own share of the roots.
# All transpiration is then taken from the model layers, and none from the soil below.
#
# Source: Gale, M. R. & Grigal, D. F. (1987): Vertical root distributions of
# northern tree species in relation to successional status. Canadian Journal of
# Forest Research 17, 829-834.

calc_root_fraction <- function(layer_thickness, beta) {
  # 1) Validate data input ----

  stopifnot(
    "layer_thickness must contain finite numeric values" =
      is.numeric(layer_thickness) && all(is.finite(layer_thickness)),
    "Must have at least one layer" =
      length(layer_thickness) >= 1,
    "Every layer must be thicker than 0 mm" =
      all(layer_thickness > 0)
  )

  stopifnot(
    "beta must be a single finite numeric value between 0 and 1" =
      is.numeric(beta) &&
      length(beta) == 1 &&
      is.finite(beta) &&
      beta > 0 &&
      beta < 1
  )

  # 2) Top and bottom of every layer in cm ----

  layers <- layer_depths(layer_thickness)

  # 3) Share of the roots in every layer ----

  # Y = share of the roots between the soil surface and depth d (cm)
  cumulative_share <- function(d, beta) {
    1 - beta^d
  }

  layers$root_fraction <-
    cumulative_share(layers$bottom_cm, beta) - cumulative_share(layers$top_cm, beta)

  # Spread the roots below the lowest layer over the model layers (see Assumption)

  layers$root_fraction <- layers$root_fraction / sum(layers$root_fraction)

  layers$root_fraction
}
