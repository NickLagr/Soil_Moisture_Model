# Input data

Put the forcing data for the Hainich forest here. Only commit data we are allowed to share.

Expected format (one row per hour), read by `R/forcing.R`:

| Column | Unit | Meaning |
|---|---|---|
| `time` | date-time (UTC) | start of the hour |
| `precipitation` | mm h⁻¹ | water input at the surface |
| `latent_heat` | W m⁻² | latent heat flux (water leaving the system) |
| `radiation` | W m⁻² | radiation at the surface |

Source of the data: _to be filled in_

## Soil profile: `soil_profile_kutsch2010.csv`

Soil properties by depth (0–60 cm) at the Hainich eddy covariance tower, typed
from Table 1 in Kutsch et al. (2010): mean and standard deviation (`_sd`) of
10 soil cores sampled in 2004. Units are in the column names (g/kg for sand,
silt, clay, organic C, inorganic C and N).

**Correction:** for 0–5 cm the paper prints a silt content of 45.9 g/kg. This
is a printing error: the file uses 459 g/kg, so that sand + silt + clay add up
to 1000 g/kg as in all other depths. Discussed with our teacher. The row is
marked in the `remark` column.

## Texture class table: `clapp_hornberger1978.csv`

Parameters of the water retention curve by USDA texture class from Clapp &
Hornberger (1978), Table 2: water content at saturation (`theta_sat`, m3 m-3),
matric potential at saturation (`psi_sat_mm`, mm) and exponent `b`. Used by the
method `"class_table"` in `R/soil_hydraulic_parameters.R`.

The column `in_bonan_table_9_2` marks the five classes that are printed in
Bonan, Table 9.2. The sandy clay loam row agrees with review question 7 of
that chapter. All 11 rows were compared with two sources that reprint the table
of Clapp & Hornberger (1978), and they agree:
- Tarboton (2003), Rainfall-Runoff Processes, Chapter 4, Table 1:
  https://hydrology.usu.edu/rrp/pdfs/ch4.pdf
- GEWEX/ISMC SoilWat slides (2017):
  https://www.gewexevents.org/wp-content/uploads/GLASS2017_SoilWat.pdf
