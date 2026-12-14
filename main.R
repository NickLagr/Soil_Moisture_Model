# main.R -----------------------------------------------------------------
# Runs the soil moisture model: loads settings, parameters and forcing,
# then runs the hourly loop in the agreed order (see README).
# All water fluxes are in mm h-1, water stored per layer in mm.

source("R/settings.R")
source("R/parameters.R")
source("R/forcing.R")
source("R/infiltration.R")
source("R/evapotranspiration.R")
source("R/root_uptake.R")
source("R/water_movement.R")
source("R/heat.R")
source("R/output.R")

forcing <- read_forcing(settings$forcing_file)
n_hours <- nrow(forcing)
n_layers <- settings$n_layers

# state variables (only main.R changes them)
storage     <- settings$initial_storage      # mm per layer
temperature <- settings$initial_temperature  # °C per layer

# results: one row per hour
results <- list(
  storage      = matrix(NA, n_hours, n_layers),  # mm per layer
  theta        = matrix(NA, n_hours, n_layers),  # m3 m-3 per layer
  temperature  = matrix(NA, n_hours, n_layers),  # °C per layer
  root_uptake  = matrix(NA, n_hours, n_layers),  # mm h-1 per layer
  layer_flux   = matrix(NA, n_hours, n_layers),  # mm h-1, flux from layer i to i+1 (last column = drainage)
  fluxes       = data.frame(infiltration = rep(NA, n_hours), runoff = NA,
                            evaporation = NA, transpiration = NA, drainage = NA)  # mm h-1
)

for (t in seq_len(n_hours)) {
  # 1. forcing for this hour
  f <- get_forcing(forcing, t)

  # 2. infiltration and runoff
  inf <- calc_infiltration(f$precipitation, storage, parameters, settings)

  # 3. evaporation (top layer) and transpiration
  et <- calc_evapotranspiration(f$latent_heat, storage, parameters, settings)

  # 4. root uptake per layer
  uptake <- calc_root_uptake(et$transpiration, storage, parameters, settings)

  # 5. water movement between layers and drainage
  flux <- calc_water_movement(storage, parameters, settings)

  # 6. update the water stored per layer
  #    TODO (together): combine infiltration, evaporation, root uptake and the
  #    layer fluxes into the change of storage in every layer for this hour

  # 7. soil temperature (uses the updated water content)
  temperature <- calc_soil_temperature(temperature, storage, f$radiation, parameters, settings)

  # 8. store results
  results$storage[t, ]     <- storage
  results$theta[t, ]       <- storage / settings$layer_thickness
  results$temperature[t, ] <- temperature
  results$root_uptake[t, ] <- uptake
  results$layer_flux[t, ]  <- flux
  results$fluxes[t, ]      <- c(inf$infiltration, inf$runoff, et$evaporation,
                                et$transpiration, flux[n_layers])
}

check_water_balance(results, settings)
save_results(results, settings)
plot_soil_moisture(results, settings)
