# forcing.R --------------------------------------------------------------
# Reads the weather data (forcing) and gives the values for one hour.
# Units after reading: precipitation in mm h-1, latent heat and radiation in W m-2.

#' Read the forcing file
#' @param path path to the forcing file (see data/README.md for the format)
#' @return data frame with one row per hour: time, precipitation, latent_heat, radiation
read_forcing <- function(path) {
  stop("read_forcing() is not implemented yet")
}

#' Forcing for one hour
#' @param forcing data frame from read_forcing()
#' @param t index of the hour
#' @return list(precipitation, latent_heat, radiation)
get_forcing <- function(forcing, t) {
  stop("get_forcing() is not implemented yet")
}
