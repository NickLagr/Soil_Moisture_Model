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
