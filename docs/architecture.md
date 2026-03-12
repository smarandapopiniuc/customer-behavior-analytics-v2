# Architecture Overview

## Pipeline Summary

'''
This pipeline transforms raw Synerise behavioral event files into a published Power BI dashboard via a Python segmentation layer and a SQL Server dimensional warehouse.


Raw Parquet Files (Synerise)
        │
        │  6 event streams:
        │  page_visit · search_query · add_to_cart
        │  remove_from_cart · product_buy · product_properties
        │
        ▼
[ Python — VS Code ]
  prepare_data.py    → load and validate parquet files
  client_segmentation.py    → clean, engineer RFM features, K-means clustering → dim_client output
        │
        ▼
[ SQL Server — SyneriseDW_v2 ]
  DDL scripts   → create star schema tables
  ETL scripts   → load transformed data
  Views         → analytical layer for Power BI
        │
        ▼
[ Power BI Service ]
  Semantic model with DAX measures
  Published dashboard — conversion funnel + segmentation
'''

## Layer Responsibilities

**Python** handles everything that requires computation — loading raw files, calculating RFM scores, and running the clustering model. Its main output is the `dim_client` table, which cannot be derived from SQL alone.

**SQL Server** is the single source of truth for the warehouse. All tables are created and loaded via versioned scripts, making the warehouse fully reproducible from scratch.

**Power BI Service** connects directly to the warehouse views. No data transformation happens inside Power BI — it is used exclusively for modeling (DAX) and visualization.

## Scope

Development and validation were performed on a one-month data slice due to local compute constraints. The pipeline is designed to scale to the full dataset with no structural changes.
