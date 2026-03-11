/* load_tables.sql
Loads CSV exports into SyneriseDW via BULK INSERT */

USE SyneriseDW_v2;
GO

/* Clear tables before reload — fact tables first (FK order) */
DELETE FROM analytics.fact_events;
DELETE FROM analytics.fact_purchases;
DELETE FROM analytics.dim_client;
DELETE FROM analytics.dim_product;
GO

/* load dim_client */
BULK INSERT analytics.dim_client
FROM 'C:\Users\smara\Documents\customer-behavior-analytics-v2\data\dim_client.csv'
WITH (
    FORMAT          = 'CSV',
    FIRSTROW        = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n',
    TABLOCK
);
GO

/* load dim_product */

BULK INSERT analytics.dim_product
FROM 'C:\Users\smara\Documents\customer-behavior-analytics-v2\data\dim_product.csv'
WITH (
    FORMAT          = 'CSV',
    FIRSTROW        = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n',
    TABLOCK
);
GO

/* load fact_purchases */

BULK INSERT analytics.fact_purchases
FROM 'C:\Users\smara\Documents\customer-behavior-analytics-v2\data\fact_purchases.csv'
WITH (
    FORMAT          = 'CSV',
    FIRSTROW        = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n',
    TABLOCK
);
GO

/* load fact_events */

BULK INSERT analytics.fact_events
FROM 'C:\Users\smara\Documents\customer-behavior-analytics-v2\data\fact_events.csv'
WITH (
    FORMAT          = 'CSV',
    FIRSTROW        = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n',
    TABLOCK
);
GO

/* Row count check after load */

SELECT 'dim_client'     AS table_name, COUNT(*) AS row_count FROM analytics.dim_client     UNION ALL
SELECT 'dim_product',                  COUNT(*)               FROM analytics.dim_product    UNION ALL
SELECT 'dim_date',                     COUNT(*)               FROM analytics.dim_date       UNION ALL
SELECT 'fact_purchases',               COUNT(*)               FROM analytics.fact_purchases UNION ALL
SELECT 'fact_events',                  COUNT(*)               FROM analytics.fact_events;
GO
