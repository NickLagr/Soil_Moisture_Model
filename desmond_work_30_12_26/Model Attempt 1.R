# Import Settings ----

# Define soil layer boundaries (cm)

soil_boundaries <- c(0, 10, 30, 50)


# Import Parameters ----

    # Will need to be remapped to the adjusted layers using the remap function

soil_layers$FC <- c(0.30, 0.32, 0.35)
soil_layers$WP <- c(0.10, 0.12, 0.15)
soil_layers$THS <- c(0.45, 0.46, 0.48)
soil_layers$root_fraction <- c(0.2, 0.6, 0.2)

# Import forcing data ----

forcing <- data.frame(
  precip = c(0.5, 0, 1.2, 0),
  PET = c(0.1, 0.15, 0.12, 0.2)
)

# Initialise the state variable variables ----

# Calculate number of layers

n_layers <- length(soil_boundaries) - 1

# Create soil layer properties

soil_layers <- data.frame(
  top = head(soil_boundaries, -1),
  bottom = tail(soil_boundaries, -1),
  thickness = diff(soil_boundaries)
)


# Import Starting Data

state.variable <- data.frame(
  SWC = c(0.25, 0.28, 0.30)
)


n_timesteps <- nrow(forcing)


SWC_output <- matrix(
  NA_real_,
  nrow = n_timesteps + 1,
  ncol = n_layers
)

colnames(SWC_output) <- paste0("Layer_", seq_len(n_layers))

# Store initial conditions

SWC_output[1, ] <- state.variable$SWC

# Run model -------------------------------------------------------------

for (t in seq_len(n_timesteps)) {
  
  # 1. Read forcing data ------------------------------------------------
  
  precip <- forcing$precip[t]
  PET <- forcing$PET[t]
  
  
  # 2. Calculate layer water storage ------------------------------------
  
  # Convert SWC into water storage (mm)
  
  storage <- state.variable$SWC * soil_layers$thickness * 10
  

  
  
  # 3. Infiltration and runoff ------------------------------------------
  
  
  
  
  infiltration_result <- infiltration(
    precip,
    state.variable,
    soil_layers
  ) # ASSUMINING THE FUNCTION WAS MADE
  
  
  
  # Add infiltrated water to each layer
  
  # Maybe add a max storage capacity if there is time
  
  storage <- storage + infiltration_result$layer_input_mm
  
  # Update temporary SWC for subsequent processes
  
  state.variable_temp <- state.variable
  state.variable_temp$SWC <- storage / (soil_layers$thickness * 10)
  
  
  # 4. Evaporation -------------------------------------------------------
  
  evaporation_mm <- evaporation(
    PET,
    state.variable_temp,
    soil_layers
  ) # ASSUMINING THE FUNCTION WAS MADE
  
  storage <- storage - evaporation_mm
  
  state.variable_temp$SWC <- storage / (soil_layers$thickness * 10)
  
  
  # 5. Root water uptake ------------------------------------------------
  
  root_uptake_mm <- root_uptake(
    PET,
    state.variable_temp,
    soil_layers
  ) # ASSUMINING THE FUNCTION WAS MADE
  
  storage <- storage - root_uptake_mm
  
  state.variable_temp$SWC <- storage / (soil_layers$thickness * 10)
  
  
  # 6. Vertical water transfer ------------------------------------------
  
  vertical_flux <- vertical_transfer(
    state.variable_temp,
    soil_layers
  )# ASSUMINING THE FUNCTION WAS MADE
  
  # Positive vertical_flux means downward movement.
  # Each flux leaves one layer and enters the layer below it.
  
  vertical_in <- c(0, vertical_flux)
  vertical_out <- c(vertical_flux, 0)
  
  storage <- storage + vertical_in - vertical_out
  
  state.variable_temp$SWC <- storage / (soil_layers$thickness * 10)
  
  
  # 7. Drainage ----------------------------------------------------------
  
  drainage_mm <- drainage(
    state.variable_temp,
    soil_layers
  ) # ASSUMINING THE FUNCTION WAS MADE
  
  # Drainage leaves the bottom layer
  
  storage[n_layers] <- storage[n_layers] - drainage_mm
  
  
  # 8. Update state.variable variables --------------------------------------------
  
  state.variable$SWC <- storage / (soil_layers$thickness * 10)
  
  
  # 9. Save output -------------------------------------------------------
  
  SWC_output[t + 1, ] <- state.variable$SWC
  
}


SWC_output <- as.data.frame(SWC_output)

SWC_output$time <- c(
  NA,
  forcing$time
)