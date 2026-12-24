-- SQL Server: run once, with sufficient permissions.
USE master;
GO
IF DB_ID(N'DW_MoroccanTalent') IS NULL
    CREATE DATABASE DW_MoroccanTalent;
GO
USE DW_MoroccanTalent;
GO
IF SCHEMA_ID(N'stg') IS NULL EXEC(N'CREATE SCHEMA stg AUTHORIZATION dbo');
GO
