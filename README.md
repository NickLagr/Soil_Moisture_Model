# Soil_Moisture_Model
A model to calculate soil moisture in the Hainich forest. Created for the university course "Ecosystem – Atmosphere Processes" (University of Göttingen, winter semester 2026/27).

Authors: Gün Barış Alkan, Harvey Fröhlich, Nick Norman Lagrain, Yik-Long Tay

## Model concept
- **One soil column** standing for a uniform patch of forest; water only moves up and down (no lateral flow).
- The column is split into **layers** (thickness set in `R/settings.R`).
- The model runs in **hourly time steps**. Each hour, the weather (forcing) brings water in and takes water out, and the processes below move water between the layers.
- **Water movement** starts as a **bucket model** (water moves down once a layer is above field capacity). A Darcy-based version can be added later and selected in `R/settings.R`.
- **Soil temperature** is modelled in a simple way alongside soil moisture.

### Forcing inputs
| Forcing | Used for |
|---|---|
| Precipitation | water input at the surface |
| Latent heat | water leaving the system (evaporation + transpiration) |
| Radiation | heating of the soil |

### Modelled processes
| Where | Process | File |
|---|---|---|
| Surface | Infiltration, runoff | `R/infiltration.R` |
| Surface → atmosphere | Evaporation (top layer only), transpiration | `R/evapotranspiration.R` |
| Soil | Root uptake (from all layers) | `R/root_uptake.R` |
| Soil | Vertical water flux between layers, drainage at the bottom | `R/water_movement.R` |
| Soil | Soil temperature | `R/heat.R` |

## Repository structure
```
main.R                 # sources everything, runs the hourly loop
R/
  settings.R           # how the model runs: layers, time period, starting values, approach switch
  parameters.R         # physical values: soil, roots, constants
  soil_hydraulic_parameters.R  # theta_sat, theta_fc, theta_wp per layer (texture class table)
  root_distribution.R  # share of the roots per layer (Gale & Grigal 1987)
  forcing.R            # reads the weather data
  infiltration.R       # infiltration and runoff
  evapotranspiration.R # splits water loss into evaporation and transpiration
  root_uptake.R        # distributes transpiration over the layers
  water_movement.R     # flux between layers and drainage (bucket, later Darcy)
  heat.R               # soil temperature
  output.R             # saving results, plots, water balance check
data/                  # input data (see data/README.md)
output/                # model results (not tracked by git)
```

## Conventions (agreed as a group; change them only together)
1. **Units:** all water fluxes in **mm per hour (mm h⁻¹)**. Water stored in a layer in **mm**; volumetric water content (m³ m⁻³) = stored water / layer thickness.
2. **State variables:** water stored per layer (mm, a vector with one value per layer) and soil temperature per layer (°C). Only `main.R` updates them.
3. **Process files only define functions.** Sourcing them must not run anything.
4. **Every process function** takes the current state, this hour's forcing and the parameters/settings, and **returns fluxes** (mm h⁻¹). Functions never change global variables. This also holds for `R/water_movement.R`: it returns the flux at every layer boundary, never updated storage, so the bucket model can later be swapped for a Darcy version without changing anything else.
5. **Order of the processes within one hour** is fixed in `main.R`, and the **storage is updated step by step** (after every process), so the next process sees the new state and no water can be taken twice:
   1. read this hour's forcing
   2. infiltration and runoff → update layer 1
   3. evaporation (top layer) and transpiration demand → update layer 1
   4. root uptake per layer → update all layers
   5. water movement between layers and drainage → update all layers
   6. check the hour (water balance, storage limits)
   7. soil temperature
   8. store results
6. **Layers are numbered from the top** (layer 1 = top layer). Number and thickness of layers are set only in `R/settings.R`; no other file may assume a fixed number of layers.
7. **Bucket model drains from top to bottom, layer by layer:** water spilling out of a layer is added to the layer below before that layer is checked, so water can pass several layers within one hour.
8. **Sub-steps:** `settings$n_substeps` sets how often water movement is calculated within one hour (bucket: 1; the Darcy version will need more). Fluxes are always reported as the mean over the hour.

## Output
- **Soil moisture per layer, every hour** (stored water in mm and volumetric water content).
- **Fluxes every hour** (mm h⁻¹): infiltration, runoff, evaporation, transpiration, root uptake per layer, flux between layers, drainage.
- **Soil temperature per layer, every hour.**
- **Water balance check every hour** (`check_hour()` in `R/output.R`): change in storage = infiltration − evaporation − root uptake − drainage, and storage stays between 0 and saturation. A warning names the hour if not.
- **Water balance check for the whole run** (`check_water_balance()`).

## How to run
1. Open the project folder in RStudio.
2. Put the forcing data into `data/` (format: see `data/README.md`).
3. Fill in `R/settings.R` and `R/parameters.R`.
   The soil water parameters (saturation, field capacity, wilting point) are calculated for the chosen layers from the soil texture and the class table of Clapp & Hornberger (1978).
4. Run `main.R`.

## How we work with git
1. **Pull** before you start.
2. Create a **branch** for your task (e.g. `infiltration-bucket`).
3. **Commit** small steps with clear messages.
4. **Push** the branch and open a **pull request**; someone else reviews and merges it into `main`.
5. Never commit copyrighted material (book chapters, lecture slides), passwords or data we are not allowed to share.

## License
MIT, see `LICENSE`.
