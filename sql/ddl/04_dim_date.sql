-- ============================================================
-- 04_dim_date.sql
-- Date dimension — generated once from the event date range
-- Covers the full date range of the loaded data slice
-- ============================================================

USE SyneriseDW_v2;
GO

IF OBJECT_ID('analytics.dim_date', 'U') IS NOT NULL
    DROP TABLE analytics.dim_date;
GO

CREATE TABLE analytics.dim_date (
    date_key        INT         NOT NULL,   -- YYYYMMDD format
    full_date       DATE        NOT NULL,
    day_of_week     VARCHAR(10) NOT NULL,   -- Monday, Tuesday...
    day_number      TINYINT     NOT NULL,   -- 1 = Monday, 7 = Sunday (ISO)
    week_number     TINYINT     NOT NULL,
    month           TINYINT     NOT NULL,
    month_name      VARCHAR(10) NOT NULL,
    quarter         TINYINT     NOT NULL,
    year            SMALLINT    NOT NULL,
    is_weekend      BIT         NOT NULL,

    CONSTRAINT PK_dim_date PRIMARY KEY (date_key)
);
GO

-- ============================================================
-- Populate dim_date for the data slice (adjust range as needed)
-- ============================================================

DECLARE @start DATE = '2022-01-01';
DECLARE @end   DATE = '2022-12-31';
DECLARE @d     DATE = @start;

WHILE @d <= @end
BEGIN
    INSERT INTO analytics.dim_date (
        date_key, full_date, day_of_week, day_number,
        week_number, month, month_name, quarter, year, is_weekend
    )
    VALUES (
        CONVERT(INT, FORMAT(@d, 'yyyyMMdd')),
        @d,
        DATENAME(WEEKDAY, @d),
        DATEPART(ISO_WEEK, @d) % 7,   -- approximation; adjust if needed
        DATEPART(WEEK, @d),
        MONTH(@d),
        DATENAME(MONTH, @d),
        DATEPART(QUARTER, @d),
        YEAR(@d),
        CASE WHEN DATEPART(WEEKDAY, @d) IN (1, 7) THEN 1 ELSE 0 END
    );
    SET @d = DATEADD(DAY, 1, @d);
END
GO
