# main.R -----------------------------------------------------------------
# Runs the soil moisture model: loads settings, parameters and forcing,
# then runs the hourly loop in the agreed order (see README), updating the
# storage step by step.
# All water fluxes are in mm h-1, water stored per layer in mm.

source("R/settings.R")
source("R/soil_hydraulic_parameters.R")
source("R/root_distribution.R")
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
  # Step by step: after every process the storage is updated, so the next
  # process sees the new state and no water can be taken twice.
  storage_start <- storage

  # 1. forcing for this hour
  f <- get_forcing(forcing, t)

  # 2. infiltration and runoff (into layer 1)
  inf <- calc_infiltration(f$precipitation, storage, parameters, settings)
  storage[1] <- storage[1] + inf$infiltration * settings$dt

  # 3. evaporation (from layer 1) and transpiration demand
  et <- calc_evapotranspiration(f$latent_heat, storage, parameters, settings)
  storage[1] <- storage[1] - et$evaporation * settings$dt

  # 4. root uptake per layer (actual transpiration = sum of root uptake)
  uptake <- calc_root_uptake(et$transpiration, storage, parameters, settings)
  storage <- storage - uptake * settings$dt

  # 5. water movement between layers (top to bottom) and drainage
  #    flux[i] = from layer i to layer i + 1, flux[n_layers] = drainage
  flux <- calc_water_movement(storage, parameters, settings)
  storage <- storage - flux * settings$dt + c(0, flux[-n_layers]) * settings$dt

  # check this hour: water balance and storage limits
  check_hour(t, storage_start, storage,
             water_in  = inf$infiltration,
             water_out = et$evaporation + sum(uptake) + flux[n_layers],
             parameters, settings)

  # 6. soil temperature (uses the updated water content)
  temperature <- calc_soil_temperature(temperature, storage, f$radiation, parameters, settings)

  # 7. store results
  results$storage[t, ]     <- storage
  results$theta[t, ]       <- storage / settings$layer_thickness
  results$temperature[t, ] <- temperature
  results$root_uptake[t, ] <- uptake
  results$layer_flux[t, ]  <- flux
  results$fluxes[t, ]      <- c(inf$infiltration, inf$runoff, et$evaporation,
                                sum(uptake), flux[n_layers])
}

check_water_balance(results, settings)
save_results(results, settings)
plot_soil_moisture(results, settings)
