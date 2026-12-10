-- int_targets
-- Purpose: 2030 targets for the 23 countries of the report, with country names and the same energy types as page 1(Lucinda's page). All target versions are kept(number_of_updates); the version choice is made in the mart layer.

SELECT
  -- Country name from the ISO code (simple CASE: one column compared to many values)
  CASE country_code
    WHEN 'AUT' THEN 'Austria'
    WHEN 'BEL' THEN 'Belgium'
    WHEN 'HRV' THEN 'Croatia'
    WHEN 'CZE' THEN 'Czechia'
    WHEN 'DNK' THEN 'Denmark'
    WHEN 'EST' THEN 'Estonia'
    WHEN 'FRA' THEN 'France'
    WHEN 'DEU' THEN 'Germany'
    WHEN 'HUN' THEN 'Hungary'
    WHEN 'IRL' THEN 'Ireland'
    WHEN 'ITA' THEN 'Italy'
    WHEN 'LVA' THEN 'Latvia'
    WHEN 'LTU' THEN 'Lithuania'
    WHEN 'NLD' THEN 'Netherlands'
    WHEN 'NOR' THEN 'Norway'
    WHEN 'POL' THEN 'Poland'
    WHEN 'PRT' THEN 'Portugal'
    WHEN 'ROU' THEN 'Romania'
    WHEN 'SVK' THEN 'Slovakia'
    WHEN 'SVN' THEN 'Slovenia'
    WHEN 'ESP' THEN 'Spain'
    WHEN 'SWE' THEN 'Sweden'
    WHEN 'CHE' THEN 'Switzerland'
  END AS country,
  country_code,

  -- Map the 17 fuel categories to the energy types used on Energy Transition (Page 1)
  CASE
    WHEN fuel_category = 'Solar' THEN 'Solar'
    WHEN fuel_category IN ('Wind', 'Onshore Wind', 'Offshore Wind') THEN 'Wind'
    WHEN fuel_category = 'Hydro' THEN 'Hydro'
    WHEN fuel_category = 'Nuclear' THEN 'Nuclear'
    WHEN fuel_category IN ('Coal', 'Gas', 'Other Fossil', 'Fossil') THEN 'Fossil'
    WHEN fuel_category = 'Bioenergy' THEN 'Bioenergy'
    -- Belgium only: hydro, bioenergy and other renewables are given as one number
    WHEN fuel_category IN ('Other Renewables', 'Hydro, bio and other renewables') THEN 'Other renewables'
    -- Stated renewables total (Germany, Estonia, Lithuania, ...)
    WHEN fuel_category = 'Renewables' THEN 'Renewables total'
    WHEN fuel_category IN ('Battery', 'Pumped hydro', 'Storage') THEN 'Storage'
    ELSE 'Other'
  END AS energy_type,

  metric,
  number_of_updates,

  -- Parts of one energy type (e.g. onshore + offshore wind) are added up
  SUM(value) AS value

FROM `europes-energy-transition.staging.stg_targets`

WHERE target_year = 2030
  AND country_code IN (
    'AUT', 'BEL', 'HRV', 'CZE', 'DNK', 'EST', 'FRA', 'DEU', 'HUN', 'IRL', 'ITA', 'LVA',
    'LTU', 'NLD', 'NOR', 'POL', 'PRT', 'ROU', 'SVK', 'SVN', 'ESP', 'SWE', 'CHE'
  )
  -- Spain, version 2: 'Wind' is already the total and includes offshore wind
  AND NOT (country_code = 'ESP' AND fuel_category = 'Offshore Wind'
           AND metric = 'capacity_total_gw' AND number_of_updates = 2)
  -- Lithuania, version 1: the capacity rows hold two conflicting lists
  AND NOT (country_code = 'LTU' AND metric = 'capacity_total_gw'
           AND number_of_updates = 1)

GROUP BY country, country_code, energy_type, metric, number_of_updates
