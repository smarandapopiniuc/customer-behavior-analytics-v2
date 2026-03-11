# Data Model

## Star Schema Diagram

                    dim_date
                       │
                       │ date_key
                       │
dim_client ──── fact_purchases ──── dim_product
  client_id │       client_id            sku
            │       sku
            │       date_key
            │       timestamp
            └──── fact_events
                    client_id
                    event_type
                    date_key
                    timestamp

## Table Definitions

### dim_client
| Column | Type | Description |
|---|---|---|
| client_id | INT | Primary key — unique customer identifier |
| rfm_recency | INT | Days since last purchase |
| rfm_frequency | INT | Total number of purchases |
| rfm_monetary | FLOAT | Total spend |
| segment | VARCHAR | K-means cluster label (e.g. Champions, At Risk) |

**Rationale** This table does not exist in the raw Synerise data — it is generated entirely by the Python segmentation layer. It was the key missing dimension in v1, where segmentation was approximated inside Power BI using DAX. Moving it to the warehouse makes it a reusable, reliable dimension available to any downstream tool.

### dim_product
| Column | Type | Description |
|---|---|---|
| sku | INT | Primary key — product identifier |
| category | VARCHAR | Product category |
| price | FLOAT | Unit price |

**Rationale** Sourced directly from `product_properties.parquet`. Isolating product attributes into a dedicated dimension avoids repeating them in every fact row and makes category-level analysis straightforward.

### dim_date
| Column | Type | Description |
|---|---|---|
| date_key | INT | Primary key (YYYYMMDD format) |
| full_date | DATE | Calendar date |
| day_of_week | VARCHAR | Monday–Sunday |
| week_number | INT | ISO week number |
| month | INT | Month number |
| quarter | INT | Quarter number |
| year | INT | Year |

**Rationale** A dedicated date dimension enables time-based analysis (weekday patterns, seasonality) without relying on timestamp functions in DAX. It is generated once from the date range of the event data.


### fact_purchases
| Column | Type | Description |
|---|---|---|
| purchase_id | INT | Surrogate primary key |
| client_id | INT | FK → dim_client |
| sku | INT | FK → dim_product |
| date_key | INT | FK → dim_date |
| timestamp | DATETIME | Exact purchase timestamp |
| quantity | INT | Units purchased |
| revenue | FLOAT | Line revenue |

**Rationale** Sourced from `product_buy.parquet`. Separated from behavioral events because purchases have a distinct grain (transaction-level) and are the primary basis for RFM scoring and revenue analysis.

### fact_events
| Column | Type | Description |
|---|---|---|
| event_id | INT | Surrogate primary key |
| client_id | INT | FK → dim_client |
| sku | INT | FK → dim_product (nullable) |
| date_key | INT | FK → dim_date |
| timestamp | DATETIME | Exact event timestamp |
| event_type | VARCHAR | page_visit, search_query, add_to_cart, remove_from_cart |

**Rationale** Consolidates the four non-purchase event streams into a single fact table using an `event_type` column. This simplifies the conversion funnel query — Visit → AddToCart → Purchase — to a single table scan rather than four separate joins.

## Modeling Decisions

**Why separate fact_purchases from fact_events?**  
Purchases drive revenue metrics and RFM scoring. Mixing them with behavioral events would force every revenue query to filter on `event_type', adding unnecessary complexity and increased risk of error.

**Why generate dim_client in Python rather than SQL?**  
RFM segmentation requires K-means clustering, which is not natively available in T-SQL. Python produces the segment labels, which are then loaded into the warehouse as a standard dimension table.

**Why no dim_client demographics (age, gender, country)?**  
The Synerise dataset does not contain reliable demographic attributes at the client level. The dimension is built exclusively from behavioral signals to avoid introducing unreliable data.
