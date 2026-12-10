--stg_entsoe_zone_hourly
--one row per price zone and hour (23 zones, 2024-2025)

#1- Casting the text timestamp to a real TIMESTAMP (UTC) and adding local berlin time as DATETIME ( The european day-ahead market defines a delivery day in central european time, Berlin in that zone)

#2- Renaming "zone" to "zone_code" (bidding zone, not always a country: DE_LU and IE_SEM cover two countries, DK_1, IT_NORD, NO_3 and SE_4 are only one of several zones of their country. The other zones of those countries are not in this dataset.) 

#3- Keeping the price and generation columns in MW (hourly mean).

#4- Keeping only the two consumption columns (pumped hydro and energy storage). The other consumption columns are more than 90 percent empty and are left out. 
--HYDRO PUMP STORAGE: When electricity is cheap then water is pumping from lower reservoir to upper (consuming electricity). When electricity prices are high then water is being released to generate electricity. This column can help us analyze the relationship between electricity prices and energy storage behaviour. 
--ENERGY STORAGE: Energy storage systems typically charge when electricity prices are low and discharge when the prices are high.
SELECT TIMESTAMP(ts_utc) AS ts_utc
      ,DATETIME(TIMESTAMP(ts_utc), 'Europe/Berlin') AS ts_local
      ,zone AS zone_code
      ,price_eur_mwh
      ,biomass
      ,fossil_gas
      ,fossil_hard_coal
      ,fossil_brown_coal_lignite
      ,fossil_coal_derived_gas
      ,fossil_oil
      ,fossil_oil_shale
      ,fossil_peat
      ,geothermal
      ,hydro_pumped_storage
      ,hydro_run_of_river_and_pondage
      ,hydro_water_reservoir
      ,marine
      ,nuclear
      ,other
      ,other_renewable
      ,solar
      ,waste
      ,wind_offshore
      ,wind_onshore
      ,energy_storage
      ,hydro_pumped_storage_consumption AS pump_consumption_mw
      ,energy_storage_consumption AS storage_consumption_mw
FROM `europes-energy-transition.raw_data.raw_entsoe_zone_hourly`
