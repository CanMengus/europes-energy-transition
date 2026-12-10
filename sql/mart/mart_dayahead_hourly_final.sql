-- mart_dayahead_hourly_final
-- Saved as a table in BigQuery. Source: mart_dayahead_hourly1 and mart_reliability_zone_year.
-- This is the table behind the Day-Ahead page of the report.
-- Adds the reliability labels per energy type and the solar and wind levels.

SELECT
  mart1.*,

  -- Reliability label per energy type (zone and year level, from the Ember comparison)
  r.solar_reliability,
  r.wind_reliability,
  r.fossil_reliability,
  r.nuclear_reliability,
  r.hydro_reliability,
  r.label_scope,

  -- Level of solar in that hour compared with the zone's own yearly maximum
  -- none = practically no generation (below 1% of the maximum, for example at night)
  -- low / medium / high = thirds of the range
  CASE
    WHEN mart1.solar_share_of_max IS NULL THEN NULL
    WHEN mart1.solar_share_of_max < 0.01 THEN 'none'
    WHEN mart1.solar_share_of_max < 1/3 THEN 'low'
    WHEN mart1.solar_share_of_max < 2/3 THEN 'medium'
    ELSE 'high'
  END AS solar_level,

  -- Same levels for wind
  CASE
    WHEN mart1.wind_share_of_max IS NULL THEN NULL
    WHEN mart1.wind_share_of_max < 0.01 THEN 'none'
    WHEN mart1.wind_share_of_max < 1/3 THEN 'low'
    WHEN mart1.wind_share_of_max < 2/3 THEN 'medium'
    ELSE 'high'
  END AS wind_level

FROM `europes-energy-transition.mart.mart_dayahead_hourly1` AS mart1
LEFT JOIN `europes-energy-transition.mart.mart_reliability_zone_year` AS r
  ON mart1.zone_code = r.zone_code
  AND mart1.year = r.year
