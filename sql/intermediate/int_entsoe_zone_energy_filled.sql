--int_entsoe_zone_energy_filled (quality step 1 of 2)
--Source: int_entsoe_zone_hourly
--one row per bidding zone, year and energy type

--Purpose: Measure how many hours of each energy type is not null.
#1- filled_hours = hours where the energy type is not null.
#2- filled_share = filled hours/hours
#3- is_reported = filled_share >= 0.90 ( Gaps are either small (up to 4.1%, IE_SEM 2024 wind) or very large (73% or more). No zone-year lies in between, so any threshold from 0.27 to 0.96 gives the same result. 0.90 is easy to explain: up to 10% missing hours is tolerated. The exact share stays visible in filled_share. )

--A reported value of 0 counts as filled. NULL means "not reported". The year is taken from the Berlin local time. 
--            NULL, There is no value for this hour,              Not-Filled
--            0,    Reported-In that hour production is zero,     Filled
--            >0,   Reported-There is a production,               Filled

WITH counts AS(
 SELECT zone_code 
        ,EXTRACT(YEAR FROM ts_local) AS year, 'solar' AS energy_type
        ,COUNT(*) AS hours, COUNTIF(solar_mw IS NOT NULL) AS filled_hours
  FROM `europes-energy-transition.intermediate.int_entsoe_zone_hourly`
  GROUP BY zone_code, year

  UNION ALL
  SELECT zone_code 
        ,EXTRACT(YEAR FROM ts_local), 'wind'
        ,COUNT(*), COUNTIF(wind_mw IS NOT NULL)
  FROM `europes-energy-transition.intermediate.int_entsoe_zone_hourly`
  GROUP BY zone_code, EXTRACT(YEAR FROM ts_local)

  UNION ALL
  SELECT zone_code 
        ,EXTRACT(YEAR FROM ts_local), 'fossil'
        ,COUNT(*), COUNTIF(fossil_mw IS NOT NULL)
  FROM `europes-energy-transition.intermediate.int_entsoe_zone_hourly`
  GROUP BY zone_code, EXTRACT(YEAR FROM ts_local)

  UNION ALL
  SELECT zone_code 
        ,EXTRACT(YEAR FROM ts_local), 'nuclear'
        ,COUNT(*), COUNTIF(nuclear_mw IS NOT NULL)
  FROM `europes-energy-transition.intermediate.int_entsoe_zone_hourly`
  GROUP BY zone_code, EXTRACT(YEAR FROM ts_local)

  UNION ALL
  SELECT zone_code 
        ,EXTRACT(YEAR FROM ts_local), 'hydro'
        ,COUNT(*), COUNTIF(hydro_mw IS NOT NULL)
  FROM `europes-energy-transition.intermediate.int_entsoe_zone_hourly`
  GROUP BY zone_code, EXTRACT(YEAR FROM ts_local)
)
SELECT zone_code
      ,year
      ,energy_type
      ,hours
      ,filled_hours
      ,SAFE_DIVIDE(filled_hours, hours)         AS filled_share
      ,SAFE_DIVIDE(filled_hours, hours) >= 0.90 AS is_reported
FROM counts
