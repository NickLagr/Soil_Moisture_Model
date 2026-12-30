
# root_distribution.R ----------------------------------------------------
# Share of the fine roots in every soil layer.
#
# Equation of Gale & Grigal (1987): Y = 1 - beta^d
#   Y = share of all roots between the soil surface and depth d (0 to 1)
#   d = depth in cm
# The share of one layer is Y at its bottom minus Y at its top.
#
# Input:  output_boundaries = depths of the layer boundaries in cm, from top to
#                             bottom, starting at 0 (e.g. c(0, 12, 24, 36))
#         beta = shape of the root profile, between 0 and 1 (no unit);
#                a higher beta means more roots in deeper soil
# Output: data frame with one row per layer: x1 and x2 (top and bottom, cm),
#         interval.length (cm), root_fraction (sum over all layers = 1)
#
# Assumption: the equation also gives some roots below the lowest layer (e.g. with three layers: 7 % below
# 36 cm for beta = 0.93). The model has no soil there, so this share is spread over
# the model layers in proportion to their own share of the roots.
# All transpiration is then taken from the model layers, and none from the soil below.
#
# Source: Gale, M. R. & Grigal, D. F. (1987): Vertical root distributions of
# northern tree species in relation to successional status. Canadian Journal of
# Forest Research 17, 829-834.

remap.root.distribution <- function(output_boundaries, beta){
  # 1) Validate data input ----
  
  stopifnot(
    "output_boundaries must contain finite numeric values" =
      is.numeric(output_boundaries) && all(is.finite(output_boundaries)),
    "Must have a minimum of 2 boundaries" = 
      length(output_boundaries) >= 2, 
    "Boundaries must between 0 and 200 cm)" = 
      all(output_boundaries >= 0 & output_boundaries <= 200),
    "Boundaries must be in ascending order and without repeat values" = 
      all(diff(output_boundaries) > 0)
  )
  
  stopifnot(
    "beta must be a single finite numeric value between 0 and 1" =
      is.numeric(beta) &&
      length(beta) == 1 &&
      is.finite(beta) &&
      beta > 0 &&
      beta < 1
  )
  
  # 2) Create data frame for output data ----
  
  n_output_segments <- length(output_boundaries) - 1
  
  output_data <- data.frame(
    x1 = head(output_boundaries, -1),
    x2 = tail(output_boundaries, -1),
    interval.length = diff(output_boundaries)
  )
  
  # Create integral function ----
  integral <- function(x, beta) {
    1 - beta^x
  }
  
  #  Calculate area under the curve
  
  output_data$root_fraction <-
    integral(output_data$x2, beta) - integral(output_data$x1, beta)
  
  # Normalise
  
  output_data$root_fraction <- output_data$root_fraction / sum(output_data$root_fraction)
  
  return(output_data)
  
}

