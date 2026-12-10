-- Keys: UTC is the stable key, local time is for hour-of-day and year
SELECT ts_utc
      ,ts_local
      ,zone_code
      ,country_code
      ,country_iso3
      ,zone_type

-- Price and its missing flag (a missing price stays NULL, never 0)
      ,price_eur_mwh
      ,is_price_missing

-- Calendar columns, all from Berlin time
-- EXTRACT takes one part (year, month, hour) of a date and returns it as a number
      ,EXTRACT(YEAR FROM ts_local) AS year
      ,EXTRACT(MONTH FROM ts_local) AS month
      ,EXTRACT(HOUR FROM ts_local) AS hour_of_day

-- DAYOFWEEK: 1 = Sunday, 7 = Saturday
      ,EXTRACT(DAYOFWEEK FROM ts_local) IN (1, 7) AS is_weekend

-- Negative price: below 0. A missing price is FALSE, not NULL
-- COALESCE returns the first value that is not NULL, so a missing price becomes FALSE here
      ,COALESCE(price_eur_mwh < 0, FALSE) AS is_negative_price

-- Spike: the zone's top 1% of prices in its year
-- PERCENT_RANK gives 0 to the most expensive hour and 1 to the cheapest, per zone and year
-- Hours without a price are never a spike
      ,PERCENT_RANK() OVER (
       PARTITION BY zone_code, EXTRACT(YEAR FROM ts_local)
       ORDER BY price_eur_mwh DESC) <= 0.01
       AND is_price_missing = FALSE AS is_price_spike

--Hourly generation by energy type in MW. A missing value stays NULL, never 0 
      ,solar_mw
      ,wind_mw
      ,fossil_mw
      ,nuclear_mw
      ,hydro_mw
      
-- Share of the zone's own maximum in that year (0 = no generation, 1 = the yearly peak)
-- MAX(...) OVER (PARTITION BY ...) puts the highest value of the zone and year on every row
-- SAFE_DIVIDE returns NULL instead of an error when dividing by 0; a missing MW stays NULL
      ,SAFE_DIVIDE(solar_mw, MAX(solar_mw) OVER (PARTITION BY zone_code, EXTRACT(YEAR FROM ts_local))) AS solar_share_of_max
      ,SAFE_DIVIDE(wind_mw, MAX(wind_mw) OVER (PARTITION BY zone_code, EXTRACT(YEAR FROM ts_local))) AS wind_share_of_max
FROM `europes-energy-transition.intermediate.int_entsoe_zone_hourly`
