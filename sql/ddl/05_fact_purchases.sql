/* 05_fact_purchases.sql
Purchase fact table - sourced from product_buy event stream
Grain: one row per purchase line item */

USE SyneriseDW_v2;
GO

IF OBJECT_ID('analytics.fact_purchases', 'U') IS NOT NULL
    DROP TABLE analytics.fact_purchases;
GO

CREATE TABLE analytics.fact_purchases (
    purchase_id     INT                 NOT NULL,
    client_id       INT                 NOT NULL,
    sku             INT                 NOT NULL,
    date_key        INT                 NOT NULL,
    timestamp       DATETIME2           NOT NULL,
    quantity        INT                 NOT NULL    DEFAULT 1,
    revenue         DECIMAL(12, 2)      NULL,

    CONSTRAINT PK_fact_purchases    PRIMARY KEY (purchase_id),
    CONSTRAINT FK_purchases_client  FOREIGN KEY (client_id)  REFERENCES analytics.dim_client (client_id),
    CONSTRAINT FK_purchases_product FOREIGN KEY (sku)        REFERENCES analytics.dim_product (sku),
    CONSTRAINT FK_purchases_date    FOREIGN KEY (date_key)   REFERENCES analytics.dim_date (date_key)
);
GO
