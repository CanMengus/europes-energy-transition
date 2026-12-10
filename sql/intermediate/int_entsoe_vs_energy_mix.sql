--int_entsoe_vs_ember(energy_mix)
--one row per country, year and focus energy group

--Purpose: Compare ENTSO-E yearly TWh ( API downloaded, country level ) with Ember (energy_mix) yearly TWh. The ratio ENTSO-E/Ember is the source of the reliability label used for the hourly data. 

--IMPORTANT: 
#1- Only 23 countries (int_dim_country)
#2- Ember groups: solar, wind (aggregate), fossil (aggregate), nuclear, hydro.
#3- ENTSO-E groups: wind = onshore + offshore; fossil = gas, hard coal,lignite, coal-derived gas, oil, oil shale, peat; hydro = run-of-river + water reservoir (pumped storage is kept out, checked against the Python comparison: CH 2024 = 16.2 TWh).
#4- Ember values below 1 TWh are labelled not_material (the ratio of very small numbers says little).
#5- Label thresholds (proposal): good >= 0.9, medium >= 0.7, weak < 0.7, check_high > 1.1.

WITH entsoe AS (
  SELECT
    country_code,
    year,
    CASE
      WHEN fuel_name = 'Solar' THEN 'solar'
      WHEN fuel_name IN ('Wind Onshore', 'Wind Offshore') THEN 'wind'
      WHEN fuel_name IN ('Fossil Gas', 'Fossil Hard coal', 'Fossil Brown coal/Lignite',
                         'Fossil Coal-derived gas', 'Fossil Oil', 'Fossil Oil shale',
                         'Fossil Peat') THEN 'fossil'
      WHEN fuel_name = 'Nuclear' THEN 'nuclear'
      WHEN fuel_name IN ('Hydro Run-of-river and pondage', 'Hydro Water Reservoir') THEN 'hydro'
    END AS energy_type,
    twh
  FROM `europes-energy-transition.staging.stg_entsoe_country_twh`
),
entsoe_group AS (
  SELECT country_code, year, energy_type, SUM(twh) AS entsoe_twh
  FROM entsoe
  WHERE energy_type IS NOT NULL
  GROUP BY country_code, year, energy_type
),
ember AS (
  SELECT
    `ISO 3 code` AS country_iso3,
    Year         AS year,
    CASE
      WHEN Subcategory = 'Fuel'           AND Variable = 'Solar'   THEN 'solar'
      WHEN Subcategory = 'Aggregate fuel' AND Variable = 'Wind'    THEN 'wind'
      WHEN Subcategory = 'Aggregate fuel' AND Variable = 'Fossil'  THEN 'fossil'
      WHEN Subcategory = 'Fuel'           AND Variable = 'Nuclear' THEN 'nuclear'
      WHEN Subcategory = 'Fuel'           AND Variable = 'Hydro'   THEN 'hydro'
    END AS energy_type,
    Value AS ember_twh
  FROM `europes-energy-transition.staging.energy_mix_reduced_columns`
  WHERE Category = 'Electricity generation'
    AND Unit = 'TWh'
    AND Year IN (2024, 2025)
)
SELECT
  c.country_code,
  c.country_iso3,
  m.year,
  m.energy_type,
  m.ember_twh,
  e.entsoe_twh,
  SAFE_DIVIDE(e.entsoe_twh, m.ember_twh) AS ratio,
  CASE
    WHEN m.ember_twh IS NULL OR m.ember_twh < 1             THEN 'not_material'
    WHEN e.entsoe_twh IS NULL                               THEN 'missing'
    WHEN SAFE_DIVIDE(e.entsoe_twh, m.ember_twh) > 1.1       THEN 'check_high'
    WHEN SAFE_DIVIDE(e.entsoe_twh, m.ember_twh) >= 0.9      THEN 'good'
    WHEN SAFE_DIVIDE(e.entsoe_twh, m.ember_twh) >= 0.7      THEN 'medium'
    ELSE 'weak'
  END AS reliability
FROM ember AS m
JOIN `europes-energy-transition.intermediate.int_dim_country` AS c
  ON c.country_iso3 = m.country_iso3
LEFT JOIN entsoe_group AS e
  ON e.country_code = c.country_code
 AND e.year = m.year
 AND e.energy_type = m.energy_type
WHERE m.energy_type IS NOT NULL;
