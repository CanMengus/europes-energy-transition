SELECT
  DATE(2015, 1, 1) AS target_date,
  ROUND(AVG(share_2015), 1) AS actual,
  ROUND(AVG(share_2015), 1) AS needed
FROM `europes-energy-transition.mart.mart_targets_progress`

UNION ALL

SELECT
  DATE(2025, 1, 1) AS target_date,
  ROUND(AVG(share_2025), 1) AS actual,
  ROUND(AVG(expected_2025), 1) AS needed
FROM `europes-energy-transition.mart.mart_targets_progress`

UNION ALL

SELECT
  DATE(2030, 1, 1) AS target_date,
  NULL AS actual,
  ROUND(AVG(target_2030), 1) AS needed
FROM `europes-energy-transition.mart.mart_targets_progress`
