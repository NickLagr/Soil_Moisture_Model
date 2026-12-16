# parameters.R -----------------------------------------------------------
# Physical values of the soil, the roots and constants.
# Write the unit and the source of every value next to it.
# Values per layer are vectors with one value per layer (layer 1 = top).

# Soil water parameters are calculated for the layers in settings.R (needs
# settings.R and soil_hydraulic_parameters.R to be sourced first, as in main.R).
soil_parameters <- get_soil_parameters(settings)

parameters <- list(
  # soil water (volumetric, m3 m-3), one value per layer
  # Source: Clapp & Hornberger (1978), as in Bonan Table 9.2, with the texture
  # from Kutsch et al. (2010), Table 1
  theta_sat = soil_parameters$theta_sat,   # water content at saturation (porosity)
  theta_fc  = soil_parameters$theta_fc,    # field capacity
  theta_wp  = soil_parameters$theta_wp,    # permanent wilting point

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
