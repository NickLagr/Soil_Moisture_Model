# parameters.R -----------------------------------------------------------
# Physical values of the soil, the roots and constants.
# Write the unit and the source of every value next to it.
# Values per layer are vectors with one value per layer (layer 1 = top).

# Soil water parameters are calculated for the layers in settings.R (needs
# settings.R and soil_hydraulic_parameters.R to be sourced first, as in main.R).
soil_parameters <- get_soil_parameters(settings)

# Shape of the root profile: beta in the equation of Gale & Grigal (1987), no unit
# (used in R/root_distribution.R, which has to be sourced first, as in main.R).
# Source: Meinen, Hertel & Leuschner (2009), Oecologia 161, 99-111, Table 4, measured
# in Hainich: beech 0.94, ash 0.92, maple 0.91 (mixed beech-ash-lime stands).
# Weighted with the species shares at the tower (65, 25 and 7 %, Kutsch et al. 2010)
# this gives 0.93.
root_beta <- 0.93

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
  root_fraction = calc_root_fraction(settings$layer_thickness, root_beta),  # share of roots per layer (sum = 1)

  # evapotranspiration
  latent_heat_vaporisation = NA,  # TODO: J kg-1 (with source)

  # soil heat (for heat.R)
  heat = list()                   # TODO: e.g. heat capacity, thermal conductivity
)
