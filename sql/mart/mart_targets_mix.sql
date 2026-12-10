-- mart_targets_mix: planned 2030 generation mix per country (share of generation, %)
SELECT
  t.country,
  t.country_code,
  t.number_of_updates,
  ROUND(SUM(CASE WHEN t.energy_type = 'Solar' THEN t.value ELSE 0 END), 1) AS solar,
  ROUND(SUM(CASE WHEN t.energy_type = 'Wind' THEN t.value ELSE 0 END), 1) AS wind,
  ROUND(SUM(CASE WHEN t.energy_type = 'Hydro' THEN t.value ELSE 0 END), 1) AS hydro,
  ROUND(SUM(CASE WHEN t.energy_type = 'Bioenergy' THEN t.value ELSE 0 END), 1) AS bioenergy,
  ROUND(SUM(CASE WHEN t.energy_type = 'Other renewables' THEN t.value ELSE 0 END), 1) AS other_renewables,
  ROUND(SUM(CASE WHEN t.energy_type = 'Nuclear' THEN t.value ELSE 0 END), 1) AS nuclear,
  ROUND(SUM(CASE WHEN t.energy_type = 'Fossil' THEN t.value ELSE 0 END), 1) AS fossil,
  ROUND(SUM(t.value), 1) AS listed_total
FROM `europes-energy-transition.intermediate.int_targets` AS t
INNER JOIN (
  -- latest version per country
  SELECT country_code, MAX(number_of_updates) AS latest_version
  FROM `europes-energy-transition.intermediate.int_targets`
  WHERE metric = 'share_of_generation_pct'
  GROUP BY country_code
) AS l
  ON t.country_code = l.country_code
 AND t.number_of_updates = l.latest_version
WHERE t.metric = 'share_of_generation_pct'
  AND t.energy_type IN ('Solar', 'Wind', 'Hydro', 'Bioenergy', 'Other renewables', 'Nuclear', 'Fossil')
GROUP BY t.country, t.country_code, t.number_of_updates
-- keep only countries whose listed types add up to about 100%
HAVING SUM(t.value) >= 95
ORDER BY t.country
