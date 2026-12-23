/* 06_Constraints_Indexes.sql — BASE NEUVE uniquement : UNIQUE, FK, CHECK et index (modèle V2). */
USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRAN;
 -- Clés métier
 ALTER TABLE dbo.dim_joueur      ADD CONSTRAINT UQ_dim_joueur      UNIQUE (player_id);
 ALTER TABLE dbo.dim_club        ADD CONSTRAINT UQ_dim_club        UNIQUE (club_id);
 ALTER TABLE dbo.dim_competition ADD CONSTRAINT UQ_dim_competition UNIQUE (competition_id);
 ALTER TABLE dbo.dim_saison      ADD CONSTRAINT UQ_dim_saison      UNIQUE (saison);
 ALTER TABLE dbo.dim_date        ADD CONSTRAINT UQ_dim_date        UNIQUE (date_complete);
 ALTER TABLE dbo.fact_performance ADD
    CONSTRAINT UQ_performance_appearance  UNIQUE (appearance_id),
    CONSTRAINT UQ_performance_player_game UNIQUE (joueur_sk,game_id);
 -- Relations
 ALTER TABLE dbo.fact_performance ADD
    CONSTRAINT FK_perf_dim_joueur      FOREIGN KEY (joueur_sk)      REFERENCES dbo.dim_joueur(joueur_sk),
    CONSTRAINT FK_perf_dim_club        FOREIGN KEY (club_sk)        REFERENCES dbo.dim_club(club_sk),
    CONSTRAINT FK_perf_dim_competition FOREIGN KEY (competition_sk) REFERENCES dbo.dim_competition(competition_sk),
    CONSTRAINT FK_perf_dim_saison      FOREIGN KEY (saison_sk)      REFERENCES dbo.dim_saison(saison_sk),
    CONSTRAINT FK_perf_dim_date        FOREIGN KEY (date_sk)        REFERENCES dbo.dim_date(date_sk);
 ALTER TABLE dbo.fact_valorisation ADD
    CONSTRAINT FK_val_joueur FOREIGN KEY (joueur_sk) REFERENCES dbo.dim_joueur(joueur_sk),
    CONSTRAINT FK_val_date   FOREIGN KEY (date_sk)   REFERENCES dbo.dim_date(date_sk);
 -- Règles métier
 ALTER TABLE dbo.fact_performance ADD CONSTRAINT CK_performance_nonnegative CHECK (minutes_jouees>=0 AND buts>=0 AND passes_decisives>=0 AND cartons_jaunes>=0 AND cartons_rouges>=0);
 ALTER TABLE dbo.fact_valorisation ADD CONSTRAINT CK_val_nonnegative CHECK (valeur_marchande_eur>=0);
 ALTER TABLE dbo.dim_date ADD CONSTRAINT CK_dim_date_consistency CHECK (date_sk=CONVERT(INT,CONVERT(CHAR(8),date_complete,112)) AND annee=YEAR(date_complete) AND trimestre=DATEPART(QUARTER,date_complete) AND mois=MONTH(date_complete) AND jour=DAY(date_complete));
 ALTER TABLE dbo.dim_joueur ADD
    CONSTRAINT CK_dim_joueur_statut CHECK (statut_reperage IN (N'Citoyenneté marocaine',N'Citoyenneté et naissance marocaines',N'Naissance au Maroc - à vérifier',N'Non identifié')),
    CONSTRAINT CK_dim_joueur_naissance CHECK (date_naissance>='19000101');
 ALTER TABLE dbo.dim_saison ADD CONSTRAINT CK_dim_saison_annee CHECK (saison BETWEEN 1800 AND 2200);
 -- Index de jointure (joueur_sk est aussi en tête de la PK ; index conservé de la V1)
 CREATE INDEX IX_perf_joueur_sk      ON dbo.fact_performance(joueur_sk);
 CREATE INDEX IX_perf_club_sk        ON dbo.fact_performance(club_sk);
 CREATE INDEX IX_perf_competition_sk ON dbo.fact_performance(competition_sk);
 CREATE INDEX IX_perf_saison_sk      ON dbo.fact_performance(saison_sk);
 CREATE INDEX IX_perf_date_sk        ON dbo.fact_performance(date_sk);
 CREATE INDEX IX_val_date            ON dbo.fact_valorisation(date_sk);
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
