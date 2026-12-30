

# Create function to interpolate between data points
# Note: assumes a linear curve between data points
# Should work for all static depth-dependent parameters e.g. FC and Wilting Point
# Function will accept intervals in the form of boundaries
remap.root.distribution <- function(output_boundaries, beta){
  # 1) Validate data input ----
  
  stopifnot(
    "output_boundaries must contain finite numeric values" =
      is.numeric(output_boundaries) && all(is.finite(output_boundaries)),
    "Must have a minimum of 2 boundaries" = 
      length(output_boundaries) >= 2, 
    "Boundaries must between 0 and 200 cm)" = 
      all(output_boundaries >= 0 & output_boundaries <= 200),
    "Boundaries must be in ascending order and without repeat values" = 
      all(diff(output_boundaries) > 0)
  )
  
  stopifnot(
    "beta must be a single finite numeric value between 0 and 1" =
      is.numeric(beta) &&
      length(beta) == 1 &&
      is.finite(beta) &&
      beta > 0 &&
      beta < 1
  )
  
  # 2) Create data frame for output data ----
  
  n_output_segments <- length(output_boundaries) - 1
  
  output_data <- data.frame(
    x1 = head(output_boundaries, -1),
    x2 = tail(output_boundaries, -1),
    interval.length = diff(output_boundaries)
  )
  
  # Create integral function ----
  integral <- function(x, beta) {
    1 - beta^x
  }
  
  #  Calculate area under the curve
  
  output_data$root_fraction <-
    integral(output_data$x2, beta) - integral(output_data$x1, beta)
  
  # Normalise
  
  output_data$root_fraction <- output_data$root_fraction / sum(output_data$root_fraction)
  
  return(output_data)
  
}
  
# Example data

input_datapoint_x <- c(0, 20, 40, 50) # Independent Variable i.e. soil depth
input_datapoint_y <- c(20, 40, 20) # Dependent Variable
output_boundaries <- c(0, 5, 20, 30, 40, 50) # Boundary between each soil layer

# test

remap.root.distribution(output_boundaries,0.93)
