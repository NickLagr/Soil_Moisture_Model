# soil hydraulic paramters. R
# soil_hydraulic_parameters.R ----------------------------------------------
# This script calculates the soil Soil water parameters per model layer, all in m3 m-3:
#   theta_sat  water content at saturation (porosity)
#   theta_fc   field capacity
#   theta_wp   permanent wilting point
#
# There are many approaches available to do just that. For now this script has one method:
#
#   "class_table"  from the USDA texture class (triangle) and the table of Clapp &
#                  Hornberger (1978), the source of Bonan's Table 9.2
#
# Two more methods (soil moisture sensors of the site, European pedotransfer
# functions euptf2) are still in review and will be added later.
#
# All the functions are set up that they work with all different layer-set ups. It works with three large layers
# but theoretically can also work with a lot of very small layers
#
# This file only defines functions. main.R calls get_soil_parameters() through
# R/parameters.R.

MM_PER_KPA <- 1000 / 9.8   # Bonan states that 1 mm of water column equals 9.8 Pa, 
                           # so 1 kPa = 1000 Pa = 1000 / 9.8 mm. The script needs this because the settings give field capacity
                           # in kPa (-33), while the Clapp & Hornberger table gives the potential at saturation in mm. Multiplying converts one to the other: -33 kPa x 102 = about -3367 mm.
WILTING_POINT_KPA <- -1500 # matric potential at the permanent wilting point, kPa (Bonan Ch. 9: suction of 150,000 mm).


# ---- layers and soil profile ---------------------------------------------

# Top, bottom and midpoint depth of every model layer.
# Input:  layer_thickness in mm, layer 1 = top (settings$layer_thickness)
# Output: data frame with top_cm, bottom_cm, mid_cm (one row per layer)
layer_depths <- function(layer_thickness) {
  # check adopted from Desmond's remap.data()
  stopifnot("every layer must be thicker than 0 mm" =
              is.numeric(layer_thickness) && all(is.finite(layer_thickness)) &&
              all(layer_thickness > 0))
  bottom_cm <- cumsum(layer_thickness) / 10
  top_cm    <- bottom_cm - layer_thickness / 10
  data.frame(top_cm = top_cm, bottom_cm = bottom_cm, mid_cm = (top_cm + bottom_cm) / 2)
}

#Read the measured soil profile
# Input: the path to the csv with one row per sampled depth (see data/README.md)
# (for hainich: "data/soil_profile_kutsch2010.csv" - the measured hainich-forest data from kutsch et al.)
# Output: dataframe as in the file
read_soil_profile <- function(path) {
  profile <- read.csv(path)
  needed <- c("depth_top_cm", "depth_bottom_cm", "sand_gkg", "silt_gkg", "clay_gkg",
              "bulk_density_gcm3", "corg_gkg")
  missing <- setdiff(needed, names(profile))
  if (length(missing) > 0) {
    stop("soil profile file has no column: ", paste(missing, collapse = ", "))
  }
  # check adopted from Desmond's remap.data()
  incomplete <- needed[colSums(is.na(profile[needed])) > 0]
  if (length(incomplete) > 0) {
    stop("soil profile file has missing values in: ", paste(incomplete, collapse = ", "))
  }
  profile
}

# Average the soil profile over every model layer


# Thickness-weighted mean of the measured depths that overlap with the layer
# (the inputs are averaged first, the parameters are calculated afterwards).
# INPUT data frame from read_soil_profile() ; layer thickness in mm (settings$layer_thickness)
# OUTPUT: data frame with one row per layer: top_cm, bottom_cm, mid_cm,
# sand_pct, silt_pct, clay_pct (mass %), bulk_density (g cm-3), corg_pct (mass %)
 
average_profile_to_layers <- function(profile, layer_thickness) {
  layers <- layer_depths(layer_thickness) # take the layers and their depth (e.g. from 10-20cm)
  columns <- c("sand_gkg", "silt_gkg", "clay_gkg", "bulk_density_gcm3", "corg_gkg") # Each of the layers needs this information
  averaged <- matrix(NA, nrow(layers), length(columns), dimnames = list(NULL, columns)) # Create an empty table to be filled by the following loops

# Originally I had the ID here to sort by midpoint; but using AI I came up with a more elegant solution: a weighted mean
#
# for (i in seq_len(nrow(layers))) {
#    # the measured depth that contains the midpoint of layer i
#    row <- which(profile$depth_top_cm <= layers$mid_cm[i] &
#                   profile$depth_bottom_cm > layers$mid_cm[i])
#    averaged[i, ] <- unlist(profile[row, columns])
#  }

  for (i in seq_len(nrow(layers))) { # apply loop once per layer:
    # cm of every measured depth that lies inside layer i
    overlap <- pmin(layers$bottom_cm[i], profile$depth_bottom_cm) - # where does the shared part of this sample and the layer end at the latest?
               pmax(layers$top_cm[i], profile$depth_top_cm) # the subtraction tells you how many cm of each sample lie inside the layer.
    overlap <- pmax(overlap, 0) # from the above substraction there are some negative results: where its negative there is no overlap. They can be set to 0 with this term.
    # The following is an error catcher: It would trigger if, say, a layer went from 50 to 70 cm:
    # the profile ends at 60 cm, so the overlaps add up to 10 cm, not 20. 
    # Without the check, the function would silently return the values of the 50-60 sample as if they described the whole layer.
    if (abs(sum(overlap) - layer_thickness[i] / 10) > 1e-6) {
      stop("layer ", i, " (", layers$top_cm[i], "-", layers$bottom_cm[i],
           " cm) is not fully covered by the soil profile data (",
           min(profile$depth_top_cm), "-", max(profile$depth_bottom_cm), " cm)")
    }
    # using the overlap we apply a weighted mean.
    averaged[i, ] <- sapply(profile[columns], weighted.mean, w = overlap)
  }
# Create a dataframe based on the weighted mean for all layers
  data.frame(
    layers,
    sand_pct     = averaged[, "sand_gkg"] / 10,
    silt_pct     = averaged[, "silt_gkg"] / 10,
    clay_pct     = averaged[, "clay_gkg"] / 10,
    bulk_density = averaged[, "bulk_density_gcm3"],
    corg_pct     = averaged[, "corg_gkg"] / 10
  )
}

# Soil profile averaged over the model layers
# INPUT; list from settings.R
# OUTPUT: data frame from average_profile_to_layers()
model_layers <- function(settings) {
  profile <- read_soil_profile(settings$soil_profile_file)
  average_profile_to_layers(profile, settings$layer_thickness)
}

# ---- method "class_table" --------------------------------------------------

# USDA soil texture class from sand, silt and clay 
#'The 12 classes of the USDA texture triangle (the triangle in Bonan Fig. 9.1).
# INPUT: mass % (vectors of the same length, each row sums to 100)
# OUTPUT: character vector with the class names
usda_texture_class <- function(sand, silt, clay) {
  if (any(abs(sand + silt + clay - 100) > 1)) {
    stop("sand + silt + clay must add up to 100 %")
  }
  # these conditions here represent the triangle. 
  class <- rep(NA_character_, length(sand))
  class[silt + 1.5 * clay < 15] <- "sand"
  class[silt + 1.5 * clay >= 15 & silt + 2 * clay < 30] <- "loamy sand"
  class[(clay >= 7 & clay < 20 & sand > 52 & silt + 2 * clay >= 30) |
        (clay < 7 & silt < 50 & silt + 2 * clay >= 30)] <- "sandy loam"
  class[clay >= 7 & clay < 27 & silt >= 28 & silt < 50 & sand <= 52] <- "loam"
  class[(silt >= 50 & clay >= 12 & clay < 27) |
        (silt >= 50 & silt < 80 & clay < 12)] <- "silt loam"
  class[silt >= 80 & clay < 12] <- "silt"
  class[clay >= 20 & clay < 35 & silt < 28 & sand > 45] <- "sandy clay loam"
  class[clay >= 27 & clay < 40 & sand > 20 & sand <= 45] <- "clay loam"
  class[clay >= 27 & clay < 40 & sand <= 20] <- "silty clay loam"
  class[clay >= 35 & sand > 45] <- "sandy clay"
  class[clay >= 40 & silt >= 40] <- "silty clay"
  class[clay >= 40 & sand <= 45 & silt < 40] <- "clay"
  class
}

# Water content at a matric potential (Clapp & Hornberger 1978, Bonan Eq. 9.6)
# psi = psi_sat * (theta / theta_sat)^(-b), solved for theta.
# Input: psi = matric potential in mm (negative),
#        theta_sat = water content at saturation in m3 m-3,
#        psi_sat = matric potential at saturation in mm (negative),
#        b = exponent
# Output: water content in m3 m-3
theta_clapp_hornberger <- function(psi, theta_sat, psi_sat, b) {
  pmin(theta_sat * (psi_sat / psi)^(1 / b), theta_sat)
}

# Soil water parameters from the texture class table
# Input: layers = data frame from average_profile_to_layers(),
#        settings = list from settings.R
# Output: data frame with one row per layer: texture_class, theta_sat, theta_fc, theta_wp
parameters_class_table <- function(layers, settings) {
  table <- read.csv(settings$class_table_file)
  class <- usda_texture_class(layers$sand_pct, layers$silt_pct, layers$clay_pct)
  if (any(class == "silt")) { # The Hornberger table has no Silt??? Thats why we use Silt loam instead. shouldnt matter for Hainich, but still a warning is posted if it was the case.
    warning("the class table has no class 'silt'; 'silt loam' is used instead")
    class[class == "silt"] <- "silt loam"
  }
  row <- match(class, table$texture_class)

  psi_fc <- settings$field_capacity_potential * MM_PER_KPA   # mm
  psi_wp <- WILTING_POINT_KPA * MM_PER_KPA                   # mm
  data.frame(
    texture_class = class,
    theta_sat = table$theta_sat[row],
    theta_fc  = theta_clapp_hornberger(psi_fc, table$theta_sat[row], table$psi_sat_mm[row], table$b[row]),
    theta_wp  = theta_clapp_hornberger(psi_wp, table$theta_sat[row], table$psi_sat_mm[row], table$b[row])
  )
}


# ---- soil parameters for the model -----------------------------------------

# Soil water parameters for the model layers (called by R/parameters.R)
# Input: settings = list from settings.R
# Output: list(theta_sat, theta_fc, theta_wp): vectors with one value per layer, m3 m-3
get_soil_parameters <- function(settings) {
  layers   <- model_layers(settings)
  estimate <- parameters_class_table(layers, settings)
  list(
    theta_sat = round(estimate$theta_sat, 3),
    theta_fc  = round(estimate$theta_fc, 3),
    theta_wp  = round(estimate$theta_wp, 3)
  )
}
