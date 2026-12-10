--int_dim_bidding_zone
--one row per ENTSO-E bidding zone (23 zones)

--Purpose: Link each bidding zone to its main country and describe how much of that country the zone covers. The country_code joins to int_dim_country ( which holds ISO3 key)

--Zone_types:

#1- single_country: The zone is one whole country
#2- multi-country: The zone covers more than one country
#3- partial_country: The zone is only one of several zones of a country.The other zones of that country are not in the data. 

SELECT 'AT' AS zone_code, 'AT' AS country_code, 'single_country' AS zone_type, 'AT' AS area_covered UNION ALL
SELECT 'BE',      'BE', 'single_country',  'BE' UNION ALL
SELECT 'CH',      'CH', 'single_country',  'CH' UNION ALL
SELECT 'CZ',      'CZ', 'single_country',  'CZ' UNION ALL
SELECT 'DE_LU',   'DE', 'multi_country',   'Germany and Luxembourg' UNION ALL
SELECT 'DK_1',    'DK', 'partial_country', 'Denmark, west only' UNION ALL
SELECT 'EE',      'EE', 'single_country',  'EE' UNION ALL
SELECT 'ES',      'ES', 'single_country',  'ES' UNION ALL
SELECT 'FR',      'FR', 'single_country',  'FR' UNION ALL
SELECT 'HR',      'HR', 'single_country',  'HR' UNION ALL
SELECT 'HU',      'HU', 'single_country',  'HU' UNION ALL
SELECT 'IE_SEM',  'IE', 'multi_country',   'Ireland and Northern Ireland' UNION ALL
SELECT 'IT_NORD', 'IT', 'partial_country', 'Italy, north only' UNION ALL
SELECT 'LT',      'LT', 'single_country',  'LT' UNION ALL
SELECT 'LV',      'LV', 'single_country',  'LV' UNION ALL
SELECT 'NL',      'NL', 'single_country',  'NL' UNION ALL
SELECT 'NO_3',    'NO', 'partial_country', 'Norway, central only' UNION ALL
SELECT 'PL',      'PL', 'single_country',  'PL' UNION ALL
SELECT 'PT',      'PT', 'single_country',  'PT' UNION ALL
SELECT 'RO',      'RO', 'single_country',  'RO' UNION ALL
SELECT 'SE_4',    'SE', 'partial_country', 'Sweden, south only' UNION ALL
SELECT 'SI',      'SI', 'single_country',  'SI' UNION ALL
SELECT 'SK',      'SK', 'single_country',  'SK'
