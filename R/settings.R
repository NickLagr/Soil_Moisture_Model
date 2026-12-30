# settings.R -------------------------------------------------------------
# How the model runs: column set-up, time period, starting values and the
# choice of approach. Physical values belong in parameters.R.

settings <- list(
  # column set-up: layer thickness in mm, layer 1 = top layer
  # (number and thickness of layers are set only here; nothing else may assume 3 layers)
  # (from the draft: 0-12 cm, 12-24 cm, 24-36 cm; bottom layer possibly to 50 cm)
  layer_thickness = c(120, 120, 120),   # mm

  # time
  dt          = 1,                      # time step in hours
  n_substeps  = 1,                      # sub-steps per hour for water movement
                                        # (bucket: 1; Darcy will need more for stability)
  start_time  = NA,                     # TODO: first hour of the simulation
  end_time    = NA,                     # TODO: last hour of the simulation

  # input / output files
  forcing_file = "data/forcing.csv",    # TODO: name of the forcing file
  output_dir   = "output",

  # starting values (one value per layer)
  initial_storage     = c(NA, NA, NA),  # TODO: water stored per layer at the start, mm
  initial_temperature = c(NA, NA, NA),  # TODO: soil temperature per layer at the start, °C

  # approach for water movement between layers: "bucket" (start) or "darcy" (later)
  water_movement = "bucket",

  # soil water parameters (calculated in R/soil_hydraulic_parameters.R) ------
  # from the texture class table of Clapp & Hornberger (1978), as in Bonan Table 9.2
  field_capacity_potential = -33,       # kPa, matric potential at field capacity: -33 or -10

  # input files for the soil water parameters
  soil_profile_file = "data/soil_profile_kutsch2010.csv",   # texture, bulk density, organic C by depth
  class_table_file  = "data/clapp_hornberger1978.csv"       # parameters by texture class
)

settings$n_layers <- length(settings$layer_thickness)
