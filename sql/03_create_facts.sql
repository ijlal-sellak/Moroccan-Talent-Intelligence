USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRAN;
CREATE TABLE dbo.fact_performance (
    performance_sk BIGINT IDENTITY(1,1) PRIMARY KEY,
    [appearance_id] NVARCHAR(50) NOT NULL,
    [game_id] INT NOT NULL,
    [joueur_sk] INT NOT NULL,
    [club_sk] INT NOT NULL,
    [competition_sk] INT NOT NULL,
    [saison_sk] INT NOT NULL,
    [date_sk] INT NOT NULL,
    [minutes_jouees] SMALLINT NOT NULL,
    [buts] SMALLINT NOT NULL,
    [passes_decisives] SMALLINT NOT NULL,
    [cartons_jaunes] SMALLINT NOT NULL,
    [cartons_rouges] SMALLINT NOT NULL,
    CONSTRAINT UQ_performance_appearance UNIQUE (appearance_id),
    CONSTRAINT UQ_performance_player_game UNIQUE (joueur_sk, game_id),
    CONSTRAINT FK_perf_dim_joueur FOREIGN KEY (joueur_sk) REFERENCES dbo.dim_joueur(joueur_sk),
    CONSTRAINT FK_perf_dim_club FOREIGN KEY (club_sk) REFERENCES dbo.dim_club(club_sk),
    CONSTRAINT FK_perf_dim_competition FOREIGN KEY (competition_sk) REFERENCES dbo.dim_competition(competition_sk),
    CONSTRAINT FK_perf_dim_saison FOREIGN KEY (saison_sk) REFERENCES dbo.dim_saison(saison_sk),
    CONSTRAINT FK_perf_dim_date FOREIGN KEY (date_sk) REFERENCES dbo.dim_date(date_sk),
    CONSTRAINT CK_performance_nonnegative CHECK (minutes_jouees>=0 AND buts>=0 AND passes_decisives>=0 AND cartons_jaunes>=0 AND cartons_rouges>=0)
);
CREATE TABLE dbo.fact_valorisation (
    valorisation_sk BIGINT IDENTITY(1,1) PRIMARY KEY,
    joueur_sk INT NOT NULL,
    date_sk INT NOT NULL,
    valeur_marchande_eur DECIMAL(18,2) NOT NULL,
    CONSTRAINT UQ_valorisation_joueur_date UNIQUE (joueur_sk,date_sk),
    CONSTRAINT FK_val_joueur FOREIGN KEY (joueur_sk) REFERENCES dbo.dim_joueur(joueur_sk),
    CONSTRAINT FK_val_date FOREIGN KEY (date_sk) REFERENCES dbo.dim_date(date_sk),
    CONSTRAINT CK_val_nonnegative CHECK (valeur_marchande_eur>=0)
);
CREATE INDEX IX_perf_joueur_sk ON dbo.fact_performance(joueur_sk);
CREATE INDEX IX_perf_club_sk ON dbo.fact_performance(club_sk);
CREATE INDEX IX_perf_competition_sk ON dbo.fact_performance(competition_sk);
CREATE INDEX IX_perf_saison_sk ON dbo.fact_performance(saison_sk);
CREATE INDEX IX_perf_date_sk ON dbo.fact_performance(date_sk);
CREATE INDEX IX_val_date ON dbo.fact_valorisation(date_sk);
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK;
 THROW;
END CATCH;
GO
