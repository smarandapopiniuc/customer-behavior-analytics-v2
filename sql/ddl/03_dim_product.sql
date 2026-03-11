/* 03_dim_product.sql
Product dimension — sourced from product_properties event stream */

USE SyneriseDW_v2;
GO

IF OBJECT_ID('analytics.dim_product', 'U') IS NOT NULL
    DROP TABLE analytics.dim_product;
GO

CREATE TABLE analytics.dim_product (
    sku             INT             NOT NULL,
    category        VARCHAR(100)    NULL,
    price           DECIMAL(10, 2)  NULL,

    CONSTRAINT PK_dim_product PRIMARY KEY (sku)
);
GO
