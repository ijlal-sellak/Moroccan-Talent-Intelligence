# 🇲🇦 Moroccan Talent Intelligence

### Performance & Market Analysis | Football Business Intelligence

![Status](https://img.shields.io/badge/Status-Final%20Review-006233)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-CC2927)
![Power BI](https://img.shields.io/badge/Power%20BI-Analytics-F2C811)
![KNIME](https://img.shields.io/badge/KNIME-Analytics-yellow)
![Domain](https://img.shields.io/badge/Domain-Sports%20Analytics-darkgreen)

---

## 01. Project Overview

**Moroccan Talent Intelligence** is an end-to-end Business Intelligence
project designed to identify, monitor and analyze Moroccan football
talent and potential national team prospects competing across
European leagues.

By transforming historical football data into structured and
actionable insights, the platform aims to support sports analysts,
scouts and decision-makers in understanding player performance,
market value evolution and emerging talent.

The project combines data engineering, dimensional modeling,
ETL processes and interactive data visualization within a unified
decision-support architecture.

With upcoming international competitions, including the 2030
FIFA World Cup, understanding the evolution of Moroccan football
talent represents a valuable analytical opportunity.

---

## 02. Business Problem

Football data is distributed across multiple heterogeneous sources,
making it difficult to obtain a consolidated view of player
performance, career progression and market valuation.

This project addresses the following question:

> How can Business Intelligence help identify, monitor and evaluate
> Moroccan football talent across European leagues through reliable,
> structured and actionable data?

---

## 03. Project Objectives

- Identify Moroccan players and potential scouting candidates.
- Analyze the geographical distribution of players across Europe.
- Monitor individual and seasonal performance.
- Evaluate playing time, appearances, goals and assists.
- Track historical market value evolution.
- Identify emerging young talents.
- Compare players across clubs, positions and competitions.
- Build a reliable and reproducible Data Warehouse.
- Evaluate and compare Pentaho and KNIME ETL solutions.
- Deliver interactive dashboards for data-driven decision-making.

---

## 04. System Architecture

![Architecture](docs/architecture/architecture_globale.png)

KNIME cleans the CSV files and fills a staging area. SQL Server assigns the
surrogate keys, checks and stores the data. Power BI imports the seven
warehouse tables. Details (in French): [architecture and model](docs/architecture/modele_dimensionnel.md).

### Results

| | |
|---|---:|
| Source rows checked | 2,690,619 |
| Rows rejected, each with a reason | 26,103 |
| Players linked to Morocco | 387 |
| Appearances in European clubs | 22,263 |
| Market valuations | 5,720 |
| Warehouse tests passed | 46 / 46 |
| SQL vs Power BI comparisons passed | 165 / 165 |

![Overview page](bi/screenshots/01_overview.png)

---

## 05. Technology Stack

| Technology | Purpose |
|---|---|
| Transfermarkt | Football data source |
| CSV | Source data storage |
| SQL Server | Data Warehouse and staging |
| SQL | Data manipulation and validation |
| KNIME | ETL development |
| Power BI | Interactive dashboards |
| DAX | Analytical measures and KPIs |
| Git & GitHub | Version control and collaboration |

---

## 06. Data Sources

The project relies on historical football data provided by
the public Transfermarkt dataset.

### Main Data Sources

- [Transfermarkt Datasets](https://github.com/dcaribou/transfermarkt-datasets)
- [Football Data on Kaggle](https://www.kaggle.com/datasets/davidcariboo/player-scores)
- [Dataset Documentation](https://github.com/dcaribou/transfermarkt-datasets/wiki)

### Source Tables

| Table | Description |
|---|---|
| players | Player identity and characteristics |
| clubs | Club information |
| competitions | Competition and league information |
| appearances | Individual match performance |
| games | Match information |
| player_valuations | Historical market valuations |
| transfers | Player transfer history — optional |
| club_games | Club match statistics — optional |
| game_lineups | Match lineups — optional |

Coverage and volumes: [`data/README.md`](data/README.md).

Raw datasets are not stored in this repository.

---

## 07. Data Warehouse Design

The Data Warehouse is based on a **Fact Constellation
Schema**, allowing multiple business processes to share common
dimensions while preserving their respective granularities.

### Dimensional Model

```mermaid
erDiagram
    DimJoueur ||--o{ FactPerformance : identifies
    DimClub ||--o{ FactPerformance : represents
    DimCompetition ||--o{ FactPerformance : contextualizes
    DimDate ||--o{ FactPerformance : dates
    DimSaison ||--o{ FactPerformance : groups

    DimJoueur ||--o{ FactValorisation : identifies
    DimDate ||--o{ FactValorisation : dates
```

### Dimension Tables

| Dimension | Description |
|---|---|
| DimJoueur | Player profile and scouting attributes |
| DimClub | Club and domestic league information |
| DimCompetition | League and competition information |
| DimDate | Temporal analysis |
| DimSaison | Football season information |

### Fact Tables

| Fact Table | Granularity | Measures |
|---|---|---|
| FactPerformance | One player per match | Minutes, goals, assists, appearances, cards |
| FactValorisation | One player per valuation date | Market value in euros |

Valuations carry no club: the source does not guarantee the club at the
valuation date. Columns: [data dictionary](docs/data_dictionary/dictionnaire_donnees.md).

---

## 08. ETL Pipeline

The ETL process is responsible for extracting, cleaning,
transforming and loading source data into the Data Warehouse.

```mermaid
flowchart LR
    A["Extract"] --> B["Stage"]
    B --> C["Clean"]
    C --> D["Transform"]
    D --> E["Validate"]
    E --> F["Load"]
    F --> G["Data Warehouse"]
```

### Extraction

- Retrieve the historical Transfermarkt dataset.
- Identify relevant source tables.
- Document the dataset version and provenance.
- Load original records into SQL staging tables.

### Transformation

- Normalize data types and date formats.
- Handle missing values and duplicate records.
- Standardize country and competition names.
- Identify Moroccan scouting candidates.
- Filter clubs within the documented European perimeter.
- Validate relationships between source tables.
- Preserve historical club and season information.

### Loading

- Populate dimension tables.
- Generate surrogate keys.
- Populate fact tables.
- Validate primary and foreign keys.
- Record rejected rows and execution logs.
- Ensure reproducible loading without duplicate records.

---

## 09. Tool Benchmark

KNIME was selected for ETL and Power BI for reporting. The choice rests on
fit with the project: free desktop version, readable workflows, visible
rejects and a tested SQL Server connection.

KNIME run times were measured. **Pentaho was not executed**, so no speed
comparison is claimed. See the [benchmark](benchmark/README.md).

---

## 10. Key Performance Indicators

Fifteen KPIs, defined in [`bi/dax`](bi/dax/README.md):

- **Performance:** active players, appearances, minutes, minutes per
  appearance, goals, assists, yellow and red cards, goals and assists per 90.
- **Market value:** latest value of a player, average, maximum and total
  value at a date, change over 12 months.

Historical valuations are never summed: each player counts once. Missing
data stays empty and is never shown as zero.

---

## 11. Power BI Dashboard

| Page | Question answered |
|---|---|
| [Overview](bi/screenshots/01_overview.png) | How many players, where, in which positions? |
| [Player Performance](bi/screenshots/02_player_performance.png) | Who plays, scores and assists? |
| [Market Intelligence](bi/screenshots/03_market_intelligence.png) | What are players worth and who is rising? |
| [Player Profile](bi/screenshots/04_player_profile.png) | What do we know about one player? |

How to open and refresh it: [Power BI guide](docs/implementation/guide_power_bi.md).

---

## 12. Repository Structure

```text
benchmark/            tool comparison and KNIME timings
bi/dashboards/        Power BI project (MTI.pbip), no data
bi/dax/               definition of the 15 KPIs
bi/semantic_model/    relationships and model choices
bi/screenshots/       real page captures and PDF
bi/validation/        SQL vs Power BI comparison
data/                 local data, not versioned
docs/                 architecture, dictionary, guides, reports, slides
etl/knime/workflows/  eight KNIME workflows
notebooks/            profiling and data quality
sql/                  V1 scripts (01 to 07)
sql/dimensions, facts, loading, migration, reporting, validation
                      current V2 model
tests/                Python tests of the quality rules
```

---

## 13. Project Status

Work is complete except for three items: the Pentaho measurements, the
migration on member 1's computer and the team review before merging. See the
[progress matrix](docs/implementation/matrice_avancement.md) and the
[delivery checklist](docs/implementation/checklist_livraison.md).

---

## 14. Getting Started

Follow the [reproduction guide](docs/implementation/guide_reproduction.md)
(in French): install, create or migrate the database, load, validate, refresh
the dashboard.

Raw data, credentials and backups must not be committed.

---

## 15. Data Quality & Validation

- [Data quality report](docs/reports/rapport_qualite_donnees.md)
- [SQL validation report](docs/validation/rapport_validation_sql.md)
- [KPI comparison](bi/validation/Recette_KPI.md)
- [Actual vs. expected report produced by KNIME, May 2026 (PDF, French)](docs/reports/Reporting_MTI_KNIME.pdf),
  from [workflow 08](etl/knime/workflows/08_Reporting/README.md)
- [First version of the same report, made outside KNIME (PDF, French)](docs/reports/Reporting_MTI_2025_26.pdf),
  from [this SQL query](sql/reporting/11_Reporting_Reel_Prevu.sql)
- [Constellation diagram in SSMS](docs/data_warehouse/screenshots/02_constellation_ssms_v2.png)
  and [demo queries](sql/reporting/12_Demo_Soutenance.sql)

Defence material (in French): [slides](docs/presentation/Presentation_MTI.pptx)
and [one guide per member](docs/presentation/guides_membres)

---

## 16. Limitations

- The platform relies on historical data, not live football data.
- Dataset coverage depends on the available source snapshot.
- Citizenship and birthplace do not independently establish
  official FIFA eligibility.
- Market valuations represent estimates rather than confirmed
  transfer prices.
- The project provides descriptive analytics and does not
  predict national team selection.
- Turkish and Russian clubs count as European (UEFA confederation).
  The team still has to confirm this choice.

---

## 17. Future Perspectives

Potential extensions include:

- Incremental ETL pipelines.
- Automated data quality monitoring.
- Advanced player comparison.
- Historical dimension management.
- Extended scouting indicators.
- Integration of additional verified football data sources.

---

## 18. References

- [Transfermarkt Datasets](https://github.com/dcaribou/transfermarkt-datasets)
- [Microsoft SQL Server Documentation](https://learn.microsoft.com/sql/)
- [KNIME Documentation](https://docs.knime.com/)
- [Microsoft Power BI](https://learn.microsoft.com/power-bi/)

---

<div align="center">

**MOROCCAN TALENT INTELLIGENCE**

*From Football Data to Strategic Insights.*

Business Intelligence Project | 2026–2027

🇲🇦

</div>
