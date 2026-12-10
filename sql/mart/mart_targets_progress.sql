-- mart_targets_progress: current renewables share vs 2030 target per country
-- Sources: intermediate.int_targets and mart.Energy_types_final (energy mix table of the Energy Transition page)
WITH per_version AS (
  SELECT
    country,
    country_code,
    number_of_updates,
    MAX(CASE WHEN energy_type = 'Renewables total' THEN value END) AS stated_total,
    SUM(CASE WHEN energy_type IN ('Solar', 'Wind', 'Hydro', 'Bioenergy', 'Other renewables')
             THEN value END) AS sum_of_parts
  FROM `europes-energy-transition.intermediate.int_targets`
  WHERE metric = 'share_of_generation_pct'
  GROUP BY country, country_code, number_of_updates
),

targets AS (
  -- latest version per country
  SELECT
    p.country,
    p.country_code,
    COALESCE(p.stated_total, p.sum_of_parts) AS target_2030
  FROM per_version AS p
  INNER JOIN (
    SELECT country_code, MAX(number_of_updates) AS latest_version
    FROM `europes-energy-transition.intermediate.int_targets`
    WHERE metric = 'share_of_generation_pct'
    GROUP BY country_code
  ) AS l
    ON p.country_code = l.country_code
   AND p.number_of_updates = l.latest_version
),

actual AS (
  -- actual renewables share
  SELECT
    `ISO 3 code` AS country_code,
    SUM(CASE WHEN Year = 2015 THEN value2 ELSE 0 END) AS share_2015,
    SUM(CASE WHEN Year = 2025 THEN value2 ELSE 0 END) AS share_2025
  FROM `europes-energy-transition.mart.Energy_types_final`
  WHERE variable2 IN ('Bioenergy', 'Hydro', 'Other renewables', 'Solar', 'Wind')
    AND Year IN (2015, 2025)
  GROUP BY `ISO 3 code`
)

SELECT
  t.country,
  t.country_code,
  ROUND(a.share_2015, 1) AS share_2015,
  ROUND(a.share_2025, 1) AS share_2025,
  ROUND(t.target_2030, 1) AS target_2030,
  -- percentage points still missing to reach the target
  ROUND(t.target_2030 - a.share_2025, 1) AS gap_to_target_pp,
  -- how much of the required increase (2015 -> 2030) is already done
  ROUND((a.share_2025 - a.share_2015) / (t.target_2030 - a.share_2015) * 100, 0) AS progress_pct,
  -- straight path from 2015 to 2030: 10 of 15 years are over in 2025
  ROUND(a.share_2015 + (t.target_2030 - a.share_2015) * 10 / 15, 1) AS expected_2025,
  CASE
    WHEN a.share_2025 >= t.target_2030 THEN 'Target reached'
    WHEN a.share_2025 >= a.share_2015 + (t.target_2030 - a.share_2015) * 10 / 15 THEN 'Ahead of path'
    ELSE 'Behind path'
  END AS status
FROM targets AS t
INNER JOIN actual AS a
  ON t.country_code = a.country_code
ORDER BY t.country
