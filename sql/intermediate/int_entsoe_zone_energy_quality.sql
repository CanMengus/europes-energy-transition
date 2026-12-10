-- int_entsoe_zone_energy_quality (quality step 2 of 2)
-- Sources: int_entsoe_zone_energy_filled, int_dim_bidding_zone,int_entsoe_vs_energy_mix
-- One row per bidding zone, year and energy type 

-- Purpose: give every zone, year and energy type one final reliability label.
#1- is_reported comes from the share of filled hours (step 1).
#2- ember_reliability comes from the ENTSO-E / Ember comparison. It is calculated at COUNTRY level.
#3- Final label (reliability):
--      not_reported  - the zone reports this energy type in less than 90
--                      percent of the hours. This comes first.
--      otherwise     - the Ember label (good, medium, weak, missing,
--                      check_high, not_material).
#4- label_scope:
--      zone          - single-country zone, the country label fits the zone.
--      country_proxy - multi-country or partial-country zone (DE_LU, IE_SEM,
--                      DK_1, IT_NORD, NO_3, SE_4). The country label is only
--                      an approximation for the zone.
-- Nothing is deleted: the share, the ratio and the Ember label stay visible.

SELECT f.zone_code
      ,z.country_code
      ,z.zone_type
      ,f.year
      ,f.energy_type
      ,f.hours
      ,f.filled_hours
      ,f.filled_share
      ,f.is_reported
      ,v.ember_twh
      ,v.entsoe_twh
      ,v.ratio       AS ember_ratio
      ,v.reliability AS ember_reliability,
  CASE
    WHEN NOT f.is_reported THEN 'not_reported'
    ELSE v.reliability
  END                AS reliability,
  CASE
    WHEN z.zone_type = 'single_country' THEN 'zone'
    ELSE 'country_proxy'
  END                AS label_scope
FROM `europes-energy-transition.intermediate.int_entsoe_zone_energy_filled` AS f
JOIN `europes-energy-transition.intermediate.int_dim_bidding_zone` AS z
  ON z.zone_code = f.zone_code
LEFT JOIN `europes-energy-transition.intermediate.int_entsoe_vs_energy_mix` AS v
  ON v.country_code = z.country_code
 AND v.year = f.year
 AND v.energy_type = f.energy_type
