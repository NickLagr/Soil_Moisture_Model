# output.R ---------------------------------------------------------------
# Saving results, plots and the water balance check.

#' Water balance check
#' @param results list built in main.R
#' @return difference between change in storage and (in - out), mm; should be ~0
check_water_balance <- function(results, settings) {
  stop("check_water_balance() is not implemented yet")
}

#' Save results as csv files in settings$output_dir
save_results <- function(results, settings) {
  stop("save_results() is not implemented yet")
}

#' Plot soil moisture per layer over time
plot_soil_moisture <- function(results, settings) {
  stop("plot_soil_moisture() is not implemented yet")
}
