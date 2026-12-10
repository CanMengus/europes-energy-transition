--stg_targets
--Purpose: Cleaned version of the raw table. One row per country, target year, fuel category, metric and update version. 

--Cleaning steps:
#1- Removing null values ( 79 rows )
#2- Keeping only 3 main metrics ( 98% of rows ). The other four metrics have 50 rows in total and are too sparse to analyse. 
#3- Fixing percentage scale. Some shares were entered on a 0-1 scale instead of 0-100. 

SELECT country_code
      ,target_year
      ,fuel_category
      ,metric,

-- Fix shares entered on a 0-1 scale (found by checking that shares
-- per country and update sum to about 1 instead of about 100)
CASE
  -- Bulgaria, update 3: all shares on 0-1 scale
  WHEN metric = 'share_of_generation_pct'
    AND country_code = 'BGR'
    AND number_of_updates = 3
    THEN value * 100

  -- Portugal, Slovenia, Estonia, Lithuania, update 2: all shares on 0-1 scale
  WHEN metric = 'share_of_generation_pct'
    AND country_code IN ('PRT', 'SVN', 'EST', 'LTU')
    AND number_of_updates = 2
    THEN value * 100

  -- Hungary, update 2: only the total renewables share (0.42) is on 0-1 scale
  WHEN metric = 'share_of_generation_pct'
    AND country_code = 'HUN'
    AND number_of_updates = 2
    AND fuel_category = 'Renewables'
    THEN value * 100

  ELSE value
END AS value,

source_id,
number_of_updates,   -- version of the country's target (1 = first, higher = newer)
collection_year      -- year the target was collected by Ember

FROM `europes-energy-transition.raw_data.raw_targets`

WHERE value IS NOT NULL
  AND metric IN ('capacity_total_gw', 'generation_twh', 'share_of_generation_pct')
