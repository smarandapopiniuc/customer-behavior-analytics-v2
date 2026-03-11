-- ============================================================
-- vw_conversion_funnel.sql
-- Conversion funnel: Visit → Search → AddToCart → Purchase
-- Used as the base layer for the Power BI funnel visual
-- ============================================================

USE SyneriseDW_v2;
GO

IF OBJECT_ID('analytics.vw_conversion_funnel', 'V') IS NOT NULL
    DROP VIEW analytics.vw_conversion_funnel;
GO

CREATE VIEW analytics.vw_conversion_funnel AS

WITH funnel_steps AS (

    -- Step 1: Unique clients who visited
    SELECT
        client_id,
        'Visit'         AS funnel_step,
        1               AS step_order
    FROM analytics.fact_events
    WHERE event_type = 'Visit'

    UNION ALL

    -- Step 2: Unique clients who searched
    SELECT
        client_id,
        'Search'        AS funnel_step,
        2               AS step_order
    FROM analytics.fact_events
    WHERE event_type = 'Search'

    UNION ALL

    -- Step 3: Unique clients who added to cart
    SELECT
        client_id,
        'AddToCart'     AS funnel_step,
        3               AS step_order
    FROM analytics.fact_events
    WHERE event_type = 'AddToCart'

    UNION ALL

    -- Step 4: Unique clients who purchased
    SELECT
        client_id,
        'purchase'      AS funnel_step,
        4               AS step_order
    FROM analytics.fact_purchases
)

SELECT
    step_order,
    funnel_step,
    COUNT(DISTINCT client_id)   AS unique_clients
FROM funnel_steps
GROUP BY step_order, funnel_step;
GO
