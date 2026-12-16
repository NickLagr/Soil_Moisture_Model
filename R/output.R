# output.R ---------------------------------------------------------------
# Saving results, plots and the water balance checks.

#' Check one hour: water balance closes and storage stays within limits
#' Called in main.R after every hour. Gives a warning (does not stop) so a
#' run can be inspected afterwards.
#' @param t index of the hour
#' @param storage_start water stored per layer at the start of the hour, mm
#' @param storage_end water stored per layer at the end of the hour, mm
#' @param water_in water entering the column this hour, mm h-1 (infiltration)
#' @param water_out water leaving the column this hour, mm h-1
#'   (evaporation + root uptake + drainage)
#' @param tol allowed rounding error, mm
check_hour <- function(t, storage_start, storage_end, water_in, water_out,
                       parameters, settings, tol = 1e-6) {
  error <- sum(storage_end - storage_start) - (water_in - water_out) * settings$dt
  if (abs(error) > tol)
    warning(sprintf("hour %d: water balance does not close (error %.6f mm)", t, error))
  if (any(storage_end < -tol))
    warning(sprintf("hour %d: negative storage in layer(s) %s", t,
                    paste(which(storage_end < -tol), collapse = ", ")))
  max_storage <- parameters$theta_sat * settings$layer_thickness
  if (!anyNA(max_storage) && any(storage_end > max_storage + tol))
    warning(sprintf("hour %d: storage above saturation in layer(s) %s", t,
                    paste(which(storage_end > max_storage + tol), collapse = ", ")))
  invisible(error)
}

#' Water balance check for the whole run
#' @param results list built in main.R
#' @return difference between change in storage and (in - out) over the whole run, mm; should be ~0
check_water_balance <- function(results, settings) {
  n <- nrow(results$storage)
  change <- sum(results$storage[n, ]) - sum(settings$initial_storage)
  f <- results$fluxes
  net <- sum(f$infiltration - f$evaporation - f$transpiration - f$drainage) * settings$dt
  error <- change - net
  message(sprintf("Water balance over the whole run: change in storage %.3f mm, in - out %.3f mm, error %.6f mm",
                  change, net, error))
  invisible(error)
}

#' Save results as csv files in settings$output_dir
save_results <- function(results, settings) {
  stop("save_results() is not implemented yet")
}

#' Plot soil moisture per layer over time
plot_soil_moisture <- function(results, settings) {
  stop("plot_soil_moisture() is not implemented yet")
}
