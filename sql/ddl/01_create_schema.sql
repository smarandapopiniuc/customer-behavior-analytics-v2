/* 01_schema
Create the SyneriseDW_v2 database and analytics schema */


USE master;
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'SyneriseDW_v2')
BEGIN
    CREATE DATABASE SyneriseDW_v2;
END
GO

USE SyneriseDW_v2;
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'analytics')
BEGIN
    EXEC('CREATE SCHEMA analytics');
END
GO
