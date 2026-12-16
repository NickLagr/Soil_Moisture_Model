library(lubridate)

# Overview of available data in the Hainich forest:
# hourly precipitation and soil water content at three depths, 2016-2017.
# Uses the measured (not gap-filled) files, so sensor gaps stay visible.

soil  <- read.csv("data/Measurements/Measurements_soil_hourly_201601_201712.csv",
                  check.names = FALSE)
meteo <- read.csv("data/Measurements/Measurements_meteo_hourly_201601_201712.csv",
                  check.names = FALSE)

# turn the time stamps (text) into date-times; the meteo file has no seconds
soil$time  <- ymd_hms(soil$TIMESTAMP_END)
meteo$time <- ymd_hm(meteo$TIMESTAMP_END)

# two plots below each other
par(mfrow = c(2, 1), mar = c(2.5, 4.5, 1, 1))

plot(meteo$time, meteo$PREC_1m_mm, type = "h",
     xlab = "", ylab = "Precipitation (mm/h)")

plot(soil$time, soil$`SWC_8cm_%`, type = "l", col = "#D55E00", ylim = c(15, 55),
     xlab = "", ylab = "Soil water content (vol. %)")
lines(soil$time, soil$`SWC_16cm_%`, col = "#0072B2")
lines(soil$time, soil$`SWC_32cm_%`, col = "black", lty = 2)
legend("bottomleft", title = "Sensor depth", legend = c("8 cm", "16 cm", "32 cm"),
       col = c("#D55E00", "#0072B2", "black"), lty = c(1, 1, 2), bty = "n")
