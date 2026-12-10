--stg_entsoe_country_twh
--one row per country, year and ENTSO-E fuel type

--Purpose: Name and type the yearly TWh table that was built from the ENTSO-E  API download. 
SELECT country AS country_code
      ,CAST(year AS INT64) AS year
      ,fuel AS fuel_name
      ,CAST(twh AS FLOAT64) AS twh
FROM `europes-energy-transition.raw_data.raw_api_country_year_fuel`
