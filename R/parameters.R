# parameters.R -----------------------------------------------------------
# Physical values of the soil, the roots and constants.
# Write the unit and the source of every value next to it.
# Values per layer are vectors with one value per layer (layer 1 = top).

parameters <- list(
  # soil water (volumetric, m3 m-3)
  theta_sat = c(NA, NA, NA),   # TODO: water content at saturation (porosity)
  theta_fc  = c(NA, NA, NA),   # TODO: field capacity
  theta_wp  = c(NA, NA, NA),   # TODO: permanent wilting point

  # water movement
  drainage_coefficient  = NA,  # TODO: bucket model, fraction of water above field capacity that moves down per hour
  infiltration_capacity = NA,  # TODO: maximum infiltration rate, mm h-1

  # roots
  root_fraction = c(NA, NA, NA),  # TODO: share of roots per layer (should sum to 1)

  # evapotranspiration
  latent_heat_vaporisation = NA,  # TODO: J kg-1 (with source)

  # soil heat (for heat.R)
  heat = list()                   # TODO: e.g. heat capacity, thermal conductivity
)
