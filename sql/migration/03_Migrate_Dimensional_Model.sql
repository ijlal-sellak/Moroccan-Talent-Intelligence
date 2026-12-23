/* 03_Migrate_Dimensional_Model.sql — migration V1 -> V2 d'une base EXISTANTE.
   - aucune ligne de fait ou de dimension supprimée ;
   - PK composites à la place de performance_sk / valorisation_sk ;
   - anciennes valeurs de clés archivées dans le schéma mig ;
   - transaction unique : toute erreur annule tout.
   Prérequis : 01 sans FAIL et 02 exécuté depuis moins de 24 h. */
USE DW_MoroccanTalent;
GO
SET NOCOUNT ON; SET XACT_ABORT ON;
SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON;

BEGIN TRY
    IF COL_LENGTH('dbo.fact_performance','performance_sk') IS NULL OR COL_LENGTH('dbo.fact_valorisation','valorisation_sk') IS NULL
        THROW 52010, N'Schéma V1 non détecté : rien à migrer.', 1;
    IF NOT EXISTS (SELECT 1 FROM msdb.dbo.backupset WHERE database_name=DB_NAME() AND type='D' AND backup_finish_date>DATEADD(HOUR,-24,GETDATE()))
        THROW 52011, N'Aucune sauvegarde complète de moins de 24 h : lancer 02_Backup_Instructions.sql.', 1;
    IF EXISTS (SELECT 1 FROM sys.foreign_key_columns WHERE COL_NAME(referenced_object_id,referenced_column_id) IN ('performance_sk','valorisation_sk'))
    OR EXISTS (SELECT 1 FROM sys.sql_modules WHERE definition LIKE '%performance[_]sk%' OR definition LIKE '%valorisation[_]sk%')
        THROW 52012, N'Une dépendance utilise encore les anciennes clés techniques.', 1;

    BEGIN TRANSACTION;

    DECLARE @np BIGINT=(SELECT COUNT_BIG(*) FROM dbo.fact_performance WITH (TABLOCKX,HOLDLOCK)),
            @nv BIGINT=(SELECT COUNT_BIG(*) FROM dbo.fact_valorisation WITH (TABLOCKX,HOLDLOCK)),
            @sql NVARCHAR(MAX);

    -- 1. Archive des anciennes clés techniques
    IF SCHEMA_ID('mig') IS NULL EXEC(N'CREATE SCHEMA mig AUTHORIZATION dbo');
    SELECT CONVERT(BIGINT,performance_sk) AS performance_sk, appearance_id INTO mig.fact_performance_cles_v1 FROM dbo.fact_performance;
    SELECT CONVERT(BIGINT,valorisation_sk) AS valorisation_sk, joueur_sk, date_sk INTO mig.fact_valorisation_cles_v1 FROM dbo.fact_valorisation;

    -- 2. Remplacement des clés primaires des faits
    SELECT @sql=N'ALTER TABLE dbo.fact_performance DROP CONSTRAINT '+QUOTENAME(name) FROM sys.key_constraints WHERE type='PK' AND parent_object_id=OBJECT_ID('dbo.fact_performance');
    EXEC(@sql);
    ALTER TABLE dbo.fact_performance DROP COLUMN performance_sk;
    ALTER TABLE dbo.fact_performance ADD CONSTRAINT PK_fact_performance PRIMARY KEY CLUSTERED (joueur_sk,club_sk,competition_sk,date_sk,saison_sk);

    SELECT @sql=N'ALTER TABLE dbo.fact_valorisation DROP CONSTRAINT '+QUOTENAME(name) FROM sys.key_constraints WHERE type='PK' AND parent_object_id=OBJECT_ID('dbo.fact_valorisation');
    EXEC(@sql);
    ALTER TABLE dbo.fact_valorisation DROP COLUMN valorisation_sk;
    ALTER TABLE dbo.fact_valorisation DROP CONSTRAINT UQ_valorisation_joueur_date;  -- devenue identique à la PK
    ALTER TABLE dbo.fact_valorisation ADD CONSTRAINT PK_fact_valorisation PRIMARY KEY CLUSTERED (joueur_sk,date_sk);

    -- 3. Noms explicites pour les PK des dimensions (noms générés en V1)
    DECLARE @t SYSNAME,@o NVARCHAR(300),@n SYSNAME;
    DECLARE c CURSOR LOCAL FAST_FORWARD FOR
        SELECT t.name, N'dbo.'+QUOTENAME(k.name) FROM sys.key_constraints k JOIN sys.tables t ON t.object_id=k.parent_object_id
        WHERE k.type='PK' AND t.schema_id=SCHEMA_ID('dbo') AND t.name LIKE 'dim[_]%' AND k.name<>'PK_'+t.name;
    OPEN c; FETCH NEXT FROM c INTO @t,@o;
    WHILE @@FETCH_STATUS=0 BEGIN SET @n=N'PK_'+@t; EXEC sp_rename @o,@n,N'OBJECT'; FETCH NEXT FROM c INTO @t,@o; END
    CLOSE c; DEALLOCATE c;

    -- 4. Règles métier supplémentaires
    ALTER TABLE dbo.dim_joueur WITH CHECK ADD CONSTRAINT CK_dim_joueur_statut CHECK
        (statut_reperage IN (N'Citoyenneté marocaine',N'Citoyenneté et naissance marocaines',N'Naissance au Maroc - à vérifier',N'Non identifié'));
    ALTER TABLE dbo.dim_joueur WITH CHECK ADD CONSTRAINT CK_dim_joueur_naissance CHECK (date_naissance>='19000101');
    ALTER TABLE dbo.dim_saison WITH CHECK ADD CONSTRAINT CK_dim_saison_annee CHECK (saison BETWEEN 1800 AND 2200);

    -- 5. Contrôles avant validation
    IF (SELECT COUNT_BIG(*) FROM dbo.fact_performance)<>@np OR (SELECT COUNT_BIG(*) FROM dbo.fact_valorisation)<>@nv
        THROW 52013, N'Le nombre de lignes a changé pendant la migration.', 1;
    IF (SELECT COUNT_BIG(*) FROM mig.fact_performance_cles_v1)<>@np OR (SELECT COUNT_BIG(*) FROM mig.fact_valorisation_cles_v1)<>@nv
        THROW 52014, N'Archive des anciennes clés incomplète.', 1;
    IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1)
        THROW 52015, N'Une clé étrangère est désactivée ou non vérifiée.', 1;

    COMMIT TRANSACTION;
    PRINT N'Migration V2 validée (COMMIT).';
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    PRINT N'Migration annulée (ROLLBACK) : la base est restée en V1.';
    THROW;
END CATCH;
GO
