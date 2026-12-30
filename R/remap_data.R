

# Create function to interpolate between data points
# Note: assumes a linear curve between data points
# Should work for all static depth-dependent parameters e.g. FC and Wilting Point
# Function will accept intervals in the form of boundaries

remap.data <- function(x, y, output_boundaries, data_type = "point" ) {
  
  # 1) Validate data input ----
  
  stopifnot(
    "Not a valid Data Type (point, interval)" =
      data_type %in% c("point", "interval")
  )
  
  stopifnot(
    "x must contain finite numeric values" =
      is.numeric(x) && all(is.finite(x)),
    "y must contain finite numeric values" =
      is.numeric(y) && all(is.finite(y)),
    "output_boundaries must contain finite numeric values" =
      is.numeric(output_boundaries) && all(is.finite(output_boundaries))
  )
  
  
  stopifnot(
    "Data points must fall between 0 and 200 cm" = 
      all(x >= 0 & x <= 200),
    "Data points must be in ascending order and without repeat values" = 
      all(diff(x) > 0)
  )
  
  stopifnot(
    "Point data requires at least two measurements" =
      data_type != "point" | length(x) >= 2,
    "Interval data requires at least one interval" =
      data_type != "interval" | length(y) >= 1
  )
  
  stopifnot(
    "Incorrect number of x and y values for data type" =
      (length(x) == length(y) & data_type == "point") |
      (length(x) == length(y) + 1 & data_type == "interval")
  )
  
  stopifnot(
    "Must have a minimum of 2 boundaries" = 
      length(output_boundaries) >= 2, 
    "Boundaries must between 0 and 200 cm)" = 
      all(output_boundaries >= 0 & output_boundaries <= 200),
    "Boundaries must be in ascending order and without repeat values" = 
      all(diff(output_boundaries) > 0)
  ) 
  
  # Warn if an output layer reaches beyond the input data. There the function uses
  # the closest value (see step 3), which is an assumption and not a measurement.
  
  if (min(output_boundaries) < x[1] || max(output_boundaries) > tail(x, 1)) {
    warning("output layers (", min(output_boundaries), "-", max(output_boundaries),
            " cm) reach beyond the data (", x[1], "-", tail(x, 1),
            " cm); the closest value is used there")
  }
  
  # 2) Create data frame for output data ----
  
  n_output_segments <- length(output_boundaries) - 1
  
  output_data <- data.frame(
    x1 = head(output_boundaries, -1),
    x2 = tail(output_boundaries, -1),
    interval.length = diff(output_boundaries),
    y = numeric(n_output_segments)
  )
  
  # 3) code differs for each data type ----
  
  if (data_type == "point") {
    
    # Maximum boundaries are added (0 cm & 200 cm) if necessary. 
    # This is to account for output intervals that sits outside the input y range.
    # Y is assumed to be equal to the closest value.
    
    if (x[1] > 0) {
      x <- c(0, x)
      y <- c(y[1], y)
    }
    
    if (tail(x, 1) < 200) {
      x <- c(x, 200)
      y <- c(y, tail(y, 1))
    }
    
    # Create data frame for input data points.
    
    input_line_segments <- data.frame(
      input_start = head(x, -1),
      input_end = tail(x, -1)
    )
    
    # Define slope and y-intercept for the linear curve between each data points
    
    input_line_segments$slope = diff(y) / diff(x)
    input_line_segments$intercept = head(y, -1) - input_line_segments$slope * head(x, -1) # y - a * x 
    
    # Calculate mean interpolated value for each output interval using integration.
    
    for (i in 1:n_output_segments) {
      
      # Define the boundaries for segment i
      
      output_start <- output_boundaries[i]
      output_end <- output_boundaries[i + 1]
      
      # Retrieve the line segments data frame as a temporary data frame
      
      temp_table <- input_line_segments
      
      # identify the overlap of the output intervals with the current table input intervals.
      # Note: intervals with no overlap are represented by start values higher than end values.
      
      temp_table$x_interval_start <- pmax(output_start, temp_table$input_start)
      temp_table$x_interval_end <- pmin(output_end, temp_table$input_end)
      
      # Create Boolean variable identifying which set of input intervals overlaps the output interval.
      
      overlap <- temp_table$x_interval_start < temp_table$x_interval_end
      
      # Filter out rows without overlap
      
      temp_table <- temp_table[overlap, ]
      
      # Use integrals to identify area under the curve.
      # Linear function: f(x) = slope * x + intercept
      # Antiderivative: F'(x) = 0.5 * slope * x^2 + intercept * x
      # Area: F'(x2) - F'(x1)
      
      integral <- function(x, slope, intercept) {
        0.5 * slope * x^2 + intercept * x
      }
      
      temp_table$area <-  # F'(x2) - F'(x1)
        integral(temp_table$x_interval_end, temp_table$slope, temp_table$intercept) -
        integral(temp_table$x_interval_start, temp_table$slope, temp_table$intercept)
      
      # Calculate mean of area. This serves as the new y value for output data
      
      output_data$y[i] <- sum(temp_table$area) / (output_end - output_start)
    }
    
  }
  
  if (data_type == "interval") {
    
    #  Maximum boundaries are added (0 cm & 200 cm) if necessary. 
    # This is to account for output intervals that sits outside the input y range.
    # Y is assumed to be equal to the closest value.
    if (x[1] > 0) {
      x <- c(0, x)
      y <- c(y[1], y)
    }
    
    if (tail(x, 1) < 200) {
      x <- c(x, 200)
      y <- c(y, tail(y, 1))
    }
    
    # Create Data frame for the line segments
    
    input_line_segments <- data.frame(
      input_start = head(x, -1),
      input_end = tail(x, -1),
      intercept = y
    )
    
    # Calculate mean interpolated value for each output interval using integration.
    
    for (i in 1:n_output_segments) {
      
      # Define the boundaries for segment i
      
      output_start <- output_boundaries[i]
      output_end <- output_boundaries[i + 1]
      
      # Retrieve the line segments data frame as a temporary data frame
      
      temp_table <- input_line_segments
      
      # identify the overlap of the output intervals with the current table input intervals.
      # Note: intervals with no overlap are represented by start values higher than end values.
      
      temp_table$x_interval_start <- pmax(output_start, temp_table$input_start)
      temp_table$x_interval_end <- pmin(output_end, temp_table$input_end)
      
      # Create Boolean variable identifying which set of input intervals overlaps the output interval.
      
      overlap <- temp_table$x_interval_start < temp_table$x_interval_end
      
      # Filter out rows without overlap
      
      temp_table <- temp_table[overlap, ]
      
      # Use integrals to identify area under the curve.
      # Linear function: f(x) = intercept
      # Antiderivative: F'(x) = intercept * x
      # Area: F'(x2) - F'(x1)
      
      integral <- function(x, intercept) {
        intercept * x
      }
      
      temp_table$area <-  # F'(x2) - F'(x1)
        integral(temp_table$x_interval_end, temp_table$intercept) -
        integral(temp_table$x_interval_start, temp_table$intercept)
      
      # Calculate mean of area. This serves as the new y value for output data
      
      output_data$y[i] <- sum(temp_table$area) / (output_end - output_start)
    }
    
  }
  
  return(output_data)
  
}
