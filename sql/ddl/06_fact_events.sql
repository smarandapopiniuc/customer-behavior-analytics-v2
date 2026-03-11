/* 06_fact_events.sql
Behavioral event fact table — consolidates 4 event streams: page_visit, search_query, add_to_cart, remove_from_cart
Grain: one row per behavioral event */

USE SyneriseDW_v2;
GO

IF OBJECT_ID('analytics.fact_events', 'U') IS NOT NULL
    DROP TABLE analytics.fact_events;
GO

CREATE TABLE analytics.fact_events (
    event_id        INT                 NOT NULL,
    client_id       INT                 NOT NULL,
    sku             INT                 NULL,       
    date_key        INT                 NOT NULL,
    timestamp       DATETIME2           NOT NULL,
    event_type      VARCHAR(20)         NOT NULL, 

    CONSTRAINT PK_fact_events       PRIMARY KEY (event_id),
    CONSTRAINT FK_events_client     FOREIGN KEY (client_id)  REFERENCES analytics.dim_client (client_id),
    CONSTRAINT FK_events_product    FOREIGN KEY (sku)        REFERENCES analytics.dim_product (sku),
    CONSTRAINT FK_events_date       FOREIGN KEY (date_key)   REFERENCES analytics.dim_date (date_key),
    CONSTRAINT CK_event_type        CHECK (event_type IN ('Visit', 'Search', 'AddToCart'))
);
GO
