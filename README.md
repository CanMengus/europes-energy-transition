# Europe's Energy Transition: From Energy Mix to Electricity Prices

Final project of the Le Wagon data analytics bootcamp (November 2026).

## Project overview

**Main question:** How is Europe's energy transition reshaping electricity prices and market dynamics? Are countries on track to meet their 2030 targets?

The report follows one story: **Energy Transition → Electricity Prices → 2030 Targets**. It looks at 23 European countries and combines four datasets:

| Data | Coverage |
|---|---|
| Energy mix (Ember) | 1990 to 2025, yearly |
| Wholesale electricity prices (Ember, based on ENTSO-E) | 2019 to 2025, monthly |
| Day-ahead prices and generation (ENTSO-E) | 2024 to 2025, hourly, 23 bidding zones |
| 2030 renewable targets (Ember) | 2030 targets, 19 countries on the Targets page |

The report is built in Looker Studio on top of BigQuery tables.

**Report:** [Open the Looker Studio report](https://datastudio.google.com/reporting/38840b4b-1328-4139-bfb1-3cd88074b063)

**Presentation video:** [Watch the final project presentation on YouTube](https://youtu.be/gvw_eumLVBA) (shared by Le Wagon)

## Key findings

- **Energy transition:** Fossil fuels have shrunk from about 55% of the electricity mix in 1990 to about 26% in the latest year, while wind and solar grow. The carbon intensity of electricity fell from about 450 to about 190 g CO2 per kWh (simple average of the countries).
- **Electricity prices:** Prices rose in every country from 2021 and peaked in 2022. The less a country depends on gas, the lower and calmer its prices. In 2025 prices are still above 2019.
- **Day-ahead market:** More renewables go together with lower prices. At high solar levels the average day-ahead price is about 33 EUR/MWh, at low solar levels about 98. For wind it is about 63 at high levels and about 90 at low levels. Negative prices are most common between 11 am and 3 pm, price spikes in the evening around 7 pm.
- **2030 targets:** Of 19 countries, 13 are behind the straight-line path to their 2030 target, 5 are ahead (Croatia, Denmark, Hungary, Lithuania, Portugal) and Norway has already reached its target.

"Go together with" is meant literally: the analysis shows that prices and renewable generation are seen together, not that one causes the other.

## Report pages

| Page | What it shows |
|---|---|
| Introduction | Main question, story and data used |
| Overview | Highlights of all pages in one view |
| 1. Energy Transition | Evolution of the energy mix since 1990, solar growth, wind growth, carbon intensity of electricity |
| 2. Electricity Prices | Average wholesale price by country, price volatility by year, prices by time period (before the crisis, build-up, 2022 peak, after the peak) |
| 3. Day-Ahead Market Prices | Hourly pattern of prices, negative-price hours, price spikes, generation by hour, average price by solar and wind level |
| 4. Targets (2030) | Progress of 19 countries towards their 2030 renewable share target: status, gap to target and a progress table |
| Summary | Four findings and three recommendations |
| Data Sources & Reliability | Reliability of the ENTSO-E generation data per country and energy type, compared with Ember |
| Final | Closing page |

### Screenshots

![Introduction](images/00_introduction.png)

![Overview](images/01_overview.png)

![1. Energy Transition](images/02_energy_transition.png)

![2. Electricity Prices](images/03_electricity_prices.png)

![3. Day-Ahead Market Prices](images/04_day_ahead_market.png)

![4. Targets (2030)](images/05_targets_2030.png)

![Summary](images/06_summary.png)

![Data Sources & Reliability](images/07_data_sources_reliability.png)

![Final](images/08_final.png)

## Team

Each team member owns one part of the report and describes it in the section below.

| Report page | Owner |
|---|---|
| 1. Energy Transition | Lucinda Gedge |
| 2. Electricity Prices | Mohamad Hajo |
| 3. Day-Ahead Market Prices | Can Mengus |
| 4. Targets (2030) | Lucinda Gedge and Can Mengus |

### Lucinda Gedge: Energy Transition and Targets (2030)

- **Energy Transition page:** prepared the staging, intermediate and mart layers for the Energy Mix data and built the charts on the page.
- **Targets page:** built the charts on the page, except the progress table.

### Mohamad Hajo: Electricity Prices

- **Electricity Prices page:** prepared the staging, intermediate and mart layers for the wholesale price data and built the charts on the page.

### Can Mengus: Day-Ahead Market Prices and Targets (2030)

- **Project idea and data exploration:** found the project topic and the datasets, and explored them in Excel before the report was built: listed the columns of each dataset and the analyses the data could support.
- **Data collection and quality:** the original ENTSO-E dataset on Kaggle covered only 18 months (2024 and the first 6 months of 2025). Downloaded the full 24 months (2024 and 2025) from the ENTSO-E Transparency Platform API with Python and a personal API key, and ran the first checks and the data quality checks in Python.
- **Day-Ahead page:** built the hourly mart table (23 bidding zones, 2024 to 2025) with calendar columns, negative-price flag, price-spike flag, solar and wind levels, and the reliability labels from the ENTSO-E and Ember comparison.
- **Targets page:** prepared the staging, intermediate and mart tables for the Targets data, and built the table "How much progress have they made?". The rest of the Targets page is Lucinda's work.
- **Report:** final review of the report pages (terms, titles, units, coverage notes).

## Repository structure

```
.
├── README.md
├── notebooks/
│   └── entsoe_api_download.ipynb      Python: ENTSO-E API download (2024 and 2025)
├── sql/
│   ├── staging/                       Rename and type the raw tables, no corrections
│   ├── intermediate/                  Dimensions, grouping of energy types, quality labels
│   └── mart/                          Tables behind the report pages
└── images/                            Report screenshots
```

### Python

`notebooks/entsoe_api_download.ipynb` downloads generation and day-ahead prices from the ENTSO-E API and joins them into one hourly table (see Data collection below). The table is loaded into BigQuery as the raw layer.

### SQL

The queries run in BigQuery, project `europes-energy-transition`, in four layers: `raw_data`, `staging`, `intermediate` and `mart`. Each file starts with a comment that explains what the view or table does. The SQL in this repository covers the Day-Ahead page and the data behind the Targets page.

| Layer | File | What it does |
|---|---|---|
| staging | `stg_entsoe_zone_hourly` | Hourly ENTSO-E data: UTC and Berlin time, zone code, price and generation in MW |
| staging | `stg_entsoe_country_twh` | Yearly TWh per country and fuel from the API download |
| staging | `stg_targets` | Cleaned 2030 targets, including the fix for shares entered on a 0 to 1 scale |
| intermediate | `int_dim_bidding_zone` | Bidding zone to country, with the zone type (single, multi or partial country) |
| intermediate | `int_dim_country` | Country codes (ISO2, ISO3) and names for the 23 countries |
| intermediate | `int_entsoe_zone_hourly` | Hourly table with the five focus energy types (solar, wind, fossil, nuclear, hydro) |
| intermediate | `int_entsoe_vs_energy_mix` | ENTSO-E versus Ember yearly TWh, ratio and reliability label per country |
| intermediate | `int_entsoe_zone_energy_filled` | Share of hours with a reported value per zone, year and energy type |
| intermediate | `int_entsoe_zone_energy_quality` | Final reliability label per zone, year and energy type |
| intermediate | `int_targets` | 2030 targets for the 23 countries, mapped to the energy types of page 1 |
| mart | `mart_dayahead_hourly1` | Hourly table with calendar columns, negative-price flag, price-spike flag, generation and share of yearly maximum |
| mart | `mart_reliability_zone_year` | One row per zone and year with one reliability column per energy type |
| mart | `mart_dayahead_hourly_final` | The table behind the Day-Ahead page: hourly table plus reliability labels and solar and wind levels |
| mart | `mart_targets_progress` | One row per country: renewables share 2015 and 2025, 2030 target, gap, progress, expected 2025 and status (behind path, ahead of path, target reached) |
| mart | `mart_targets_mix` | Planned 2030 generation mix per country |
| mart | `mart_targets_capacity` | Solar and wind capacity targets (GW) per country and version |
| mart | `mart_targets_path` | Average share of renewables: actual versus needed path to 2030 |

## Pipeline

```mermaid
flowchart LR
    A[ENTSO-E API<br/>Python notebook] --> R[raw_data]
    B[Ember datasets<br/>energy mix, wholesale prices, targets] --> R
    R --> S[staging<br/>rename and type]
    S --> I[intermediate<br/>dimensions, energy types, quality labels]
    I --> M[mart<br/>tables for the report]
    M --> L[Looker Studio report]
```

## Data sources

| Source | Used for | Link |
|---|---|---|
| ENTSO-E Transparency Platform | Hourly day-ahead prices and generation by bidding zone, 2024 to 2025 | https://transparency.entsoe.eu |
| Ember, Electricity Data Explorer | Yearly generation, capacity and emissions by country (CC BY 4.0) | https://ember-energy.org/data/data-product/data-explorer/ |
| Ember, European Wholesale Electricity Price Data | Monthly day-ahead prices by country, based on ENTSO-E data and cleaned by Ember | https://ember-energy.org/data/european-wholesale-electricity-price-data |
| Ember, 2030 Global Renewable Target Tracker | National 2030 renewable targets | https://ember-energy.org/data/global-renewable-power-target-tracker-2030/ |

## Methodology

### Data collection

Before the report was built, the datasets were explored in Excel: the columns of each dataset and the analyses the data could support were listed. This shaped the questions the report answers.

The ENTSO-E data was downloaded for the full 24 months of 2024 and 2025 with Python through the ENTSO-E Transparency Platform API. The original Kaggle dataset covered only 18 months (2024 and the first 6 months of 2025). The first checks and the data quality checks were done in Python before the data was loaded into BigQuery.

The download code is in [`notebooks/entsoe_api_download.ipynb`](notebooks/entsoe_api_download.ipynb). It downloads generation by country (23 countries), generation by bidding zone (6 zones) and day-ahead prices (23 zones), and joins them into one hourly table with 403,512 rows.

To run it yourself you need a free ENTSO-E API token. In Google Colab, store the token as a secret named `ENTSOE_TOKEN`. The token is not part of this repository.

### Day-Ahead page definitions

- **Negative price:** an hour with a day-ahead price below 0 EUR/MWh. Hours without a price are never counted as negative.
- **Price spike:** an hour in the zone's own top 1% of day-ahead prices, calculated per zone and per year (about 88 hours a year). The threshold therefore differs by zone (100 to 510 EUR/MWh in 2024). Negative prices are never spikes, and hours without a price are not ranked.
- **Solar and wind level:** each hour's generation compared with the zone's own yearly maximum.
  - None: below 1% of the maximum (for example solar at night)
  - Low: 1% to 33%
  - Medium: 33% to 67%
  - High: above 67%

  Levels are relative to each zone, so "high" does not mean the same MW in every zone.

### Targets page definitions

- **Expected 2025:** the share a country would have reached in 2025 if it had moved in a straight line from its 2015 share to its 2030 target.
- **Status:** Target reached (2025 share is at or above the 2030 target), Ahead of path (at or above Expected 2025), Behind path (below Expected 2025).
- **Progress (%):** (share 2025 minus share 2015) divided by (target 2030 minus share 2015).

### Country coverage

| Report page | Coverage |
|---|---|
| Energy Mix | 23 countries |
| Electricity Prices (wholesale) | 23 countries, 2019 to 2025 |
| Day-Ahead Market Prices | 23 countries, one bidding zone per country (for some countries a single zone, see below) |
| Targets (2030) | 19 of the 23 countries. Czechia, Slovakia and Sweden have no 2030 renewable share target in Ember's tracker data |
| Data Sources & Reliability | 23 countries |

### Data coverage and limits

- Day-ahead prices (ENTSO-E): hourly, 23 bidding zones, 2024 to 2025.
- Wholesale prices: monthly, 2019 to 2025, 23 countries (the raw Ember file covers 2015 to February 2026).
- Some countries are represented by one bidding zone only (for example Italy = IT_NORD). Their reliability labels compare the whole country with Ember (`label_scope = country_proxy`): DE_LU, IE_SEM, DK_1, IT_NORD, NO_3, SE_4.

## Limitations

- **Partial zones:** Day-ahead data is by bidding zone, not by country. DK_1, IT_NORD, NO_3 and SE_4 are only one of several zones of their country (west Denmark, north Italy, central Norway, south Sweden). DE_LU covers Germany and Luxembourg, IE_SEM covers Ireland and Northern Ireland. The Day-Ahead page therefore describes these zones, not whole countries. For example, most Italian wind capacity is in the south and is not part of IT_NORD.
- **Reliability labels:** ENTSO-E generation is compared with Ember at country level. For the six zones above, the country label is only an approximation (`label_scope = country_proxy`). Generation charts should be read together with the reliability table; prices are reliable in all 23 zones.
- **Price spike rule:** A spike is an hour in the zone's own top 1% of prices in a year. This is a choice, not a standard. The threshold differs by zone (100 to 510 EUR/MWh in 2024), so spikes in zones with a flat price level are less dramatic.
- **Solar and wind levels:** Levels are relative to each zone's own yearly maximum, so "high" does not mean the same MW everywhere.
- **Targets page:** Czechia, Slovakia and Sweden have no 2030 renewable share target in Ember's data, so the page covers 19 of the 23 countries. "Expected 2025" assumes a straight line from 2015 to 2030. It is a reference path, not a forecast.
- **Averages:** Carbon intensity and the Targets summary lines are simple averages of the countries, not weighted by production.
- **Association, not causation:** The report shows that renewable generation and prices move together. It does not test for cause.
- **Coverage:** Day-ahead data covers 2024 and 2025 only. Wholesale prices cover 2019 to 2025. The raw Ember wholesale file reaches February 2026, but the report uses full years only.
