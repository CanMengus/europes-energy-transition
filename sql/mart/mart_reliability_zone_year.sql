-- Each zone and year has one row per energy type
-- MAX(CASE WHEN ...) moves the label of one energy type into its own column
-- Only one row matches per group, so MAX simply returns that label
SELECT zone_code
      ,year

      ,MAX(CASE WHEN energy_type = 'solar' THEN reliability END) AS solar_reliability,
       MAX(CASE WHEN energy_type = 'wind' THEN reliability END) AS wind_reliability,
       MAX(CASE WHEN energy_type = 'fossil' THEN reliability END) AS fossil_reliability,
       MAX(CASE WHEN energy_type = 'nuclear' THEN reliability END) AS nuclear_reliability,
       MAX(CASE WHEN energy_type = 'hydro' THEN reliability END) AS hydro_reliability,
-- label_scope is the same for all energy types of a zone
       MAX(label_scope) AS label_scope
FROM `europes-energy-transition.intermediate.int_entsoe_zone_energy_quality`
GROUP BY zone_code, year
