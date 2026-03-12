/* 07_indexes.sql
Performance indexes on FK columns in fact tables
Run after tables are loaded */

USE SyneriseDW_v2;
GO

/* fact_purchases */
CREATE INDEX IX_fact_purchases_client  ON analytics.fact_purchases (client_id);
CREATE INDEX IX_fact_purchases_sku     ON analytics.fact_purchases (sku);
CREATE INDEX IX_fact_purchases_date    ON analytics.fact_purchases (date_key);
GO

/* fact_events */
CREATE INDEX IX_fact_events_client     ON analytics.fact_events (client_id);
CREATE INDEX IX_fact_events_date       ON analytics.fact_events (date_key);
CREATE INDEX IX_fact_events_type       ON analytics.fact_events (event_type);
GO
