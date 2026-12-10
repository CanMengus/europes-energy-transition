-- mart_targets_capacity: solar and wind capacity targets (GW) per country and version
SELECT
  t.country,
  t.country_code,
  t.number_of_updates,
  CASE WHEN t.number_of_updates = l.latest_version THEN 'Yes' ELSE 'No' END AS is_latest,
  -- no ELSE branch: NULL means the plan does not state this value
  ROUND(SUM(CASE WHEN t.energy_type = 'Solar' THEN t.value END), 1) AS solar_gw,
  ROUND(SUM(CASE WHEN t.energy_type = 'Wind' THEN t.value END), 1) AS wind_gw
FROM `europes-energy-transition.intermediate.int_targets` AS t
INNER JOIN (
  -- latest version per country
  SELECT country_code, MAX(number_of_updates) AS latest_version
  FROM `europes-energy-transition.intermediate.int_targets`
  WHERE metric = 'capacity_total_gw'
    AND energy_type IN ('Solar', 'Wind')
  GROUP BY country_code
) AS l
  ON t.country_code = l.country_code
WHERE t.metric = 'capacity_total_gw'
  AND t.energy_type IN ('Solar', 'Wind')
GROUP BY t.country, t.country_code, t.number_of_updates, l.latest_version
ORDER BY t.country, t.number_of_updates
