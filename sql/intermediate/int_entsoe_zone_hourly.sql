--int_entsoe_zone_hourly (step 1 of 2)
--one row per price zone and hour ( 23 zones, 2024-2025)

--IMPORTANT:
#1- Adding the main country ( country_code, country_iso3 ) and the zone type from int_dim_bidding zone and int_dim_country. 
#2- Adding is_price_missing (TRUE where the price is NULL). The price itself stays NULL, its never filled. 
#3- Groups the generation columns into the five focus fuels, in MW solar=solar
--                                                                 wind=onshore + offshore
--                                                                 fossil=gas, hardcoal,        lignite, coal-derived gas, oil, oil shale, peat
--                                                                 nuclear=nuclear
--                                                                 hydro=run of river and pondage + water reservoir. Pumped storage is not part of hydro, it has its own column.
#4- A group is NULL when ALL its parts are NULL. (never turned into 0)
#5- Keeping pumped storage, energy storage and their consumption columns as they are for the storage analysis. 

--COALESCE(a, b): It gives first NOT NULL value. If both values are NULL, the result is NULL. We are checking here if the group is completely NULL. 

--IFNULL(a, 0): If "a" is empty then it returns 0. Purpose is summing all if one value is empty and another is filled. if both are empty then it returns 0. 

SELECT
  s.ts_utc,
  s.ts_local,
  s.zone_code,
  z.country_code,
  c.country_iso3,
  z.zone_type,
  s.price_eur_mwh,
  s.price_eur_mwh IS NULL AS is_price_missing,

  s.solar AS solar_mw,

  CASE
    WHEN COALESCE(s.wind_onshore, s.wind_offshore) IS NULL THEN NULL
    ELSE IFNULL(s.wind_onshore, 0) + IFNULL(s.wind_offshore, 0)
  END AS wind_mw,

  CASE
    WHEN COALESCE(s.fossil_gas, s.fossil_hard_coal, s.fossil_brown_coal_lignite,
                  s.fossil_coal_derived_gas, s.fossil_oil, s.fossil_oil_shale,
                  s.fossil_peat) IS NULL THEN NULL
    ELSE IFNULL(s.fossil_gas, 0) + IFNULL(s.fossil_hard_coal, 0)
       + IFNULL(s.fossil_brown_coal_lignite, 0) + IFNULL(s.fossil_coal_derived_gas, 0)
       + IFNULL(s.fossil_oil, 0) + IFNULL(s.fossil_oil_shale, 0)
       + IFNULL(s.fossil_peat, 0)
  END AS fossil_mw,

  s.nuclear AS nuclear_mw,

  CASE
    WHEN COALESCE(s.hydro_run_of_river_and_pondage, s.hydro_water_reservoir) IS NULL THEN NULL
    ELSE IFNULL(s.hydro_run_of_river_and_pondage, 0) + IFNULL(s.hydro_water_reservoir, 0)
  END AS hydro_mw,

  s.hydro_pumped_storage      AS hydro_pumped_storage_mw,
  s.pump_consumption_mw,
  s.energy_storage            AS energy_storage_mw,
  s.storage_consumption_mw
FROM `europes-energy-transition.staging.stg_entsoe_zone_hourly` AS s
LEFT JOIN `europes-energy-transition.intermediate.int_dim_bidding_zone` AS z
  ON z.zone_code = s.zone_code
LEFT JOIN `europes-energy-transition.intermediate.int_dim_country` AS c
  ON c.country_code = z.country_code;
