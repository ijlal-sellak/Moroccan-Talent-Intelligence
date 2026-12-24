USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
-- Run before and after loading. Counts can be zero before loading.
DECLARE @Expected TABLE (fact SYSNAME, dimension SYSNAME, key_col SYSNAME);
INSERT @Expected VALUES
 ('fact_performance','dim_joueur','joueur_sk'),
 ('fact_performance','dim_club','club_sk'),
 ('fact_performance','dim_competition','competition_sk'),
 ('fact_performance','dim_saison','saison_sk'),
 ('fact_performance','dim_date','date_sk'),
 ('fact_valorisation','dim_joueur','joueur_sk'),
 ('fact_valorisation','dim_date','date_sk');
SELECT e.*, CASE WHEN EXISTS (
 SELECT 1 FROM sys.foreign_keys fk
 JOIN sys.foreign_key_columns fc ON fc.constraint_object_id=fk.object_id
 WHERE fk.parent_object_id=OBJECT_ID('dbo.'+e.fact)
 AND fk.referenced_object_id=OBJECT_ID('dbo.'+e.dimension)
 AND COL_NAME(fc.parent_object_id,fc.parent_column_id)=e.key_col
 AND COL_NAME(fc.referenced_object_id,fc.referenced_column_id)=e.key_col
 AND fk.is_disabled=0 AND fk.is_not_trusted=0
 AND (SELECT COUNT(*) FROM sys.foreign_key_columns x WHERE x.constraint_object_id=fk.object_id)=1
) THEN 'PASS' ELSE 'FAIL' END AS status
FROM @Expected e;

SELECT t.name, i.name AS primary_key
FROM sys.tables t LEFT JOIN sys.indexes i ON i.object_id=t.object_id AND i.is_primary_key=1
WHERE SCHEMA_NAME(t.schema_id)='dbo'
AND t.name IN ('dim_joueur','dim_club','dim_competition','dim_date','dim_saison','fact_performance','fact_valorisation');

SELECT COUNT(*) AS fact_to_fact_links FROM sys.foreign_keys
WHERE parent_object_id IN (OBJECT_ID('dbo.fact_performance'),OBJECT_ID('dbo.fact_valorisation'))
AND referenced_object_id IN (OBJECT_ID('dbo.fact_performance'),OBJECT_ID('dbo.fact_valorisation'));

SELECT OBJECT_NAME(parent_object_id) AS table_name, name, is_disabled,is_not_trusted FROM sys.check_constraints;
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO
