# 🇲🇦 Moroccan Talent Intelligence

### Performance & Market Analysis | Football Business Intelligence

![Status](https://img.shields.io/badge/Status-In%20Development-orange)
![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-CC2927)
![Power BI](https://img.shields.io/badge/Power%20BI-Analytics-F2C811)
![Pentaho](https://img.shields.io/badge/Pentaho-Data%20Integration-blue)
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

```mermaid
flowchart TD
    A["Transfermarkt Dataset"] --> B["CSV / DuckDB"]
    B --> C["SQL Staging Area"]

    C --> D["Pentaho PDI"]
    C --> E["KNIME Analytics Platform"]

    D --> F["ETL Benchmark"]
    E --> F

    F --> G["Selected ETL Pipeline"]
    G --> H["SQL Server Data Warehouse"]

    H --> I["Semantic Model & DAX"]
    I --> J["Power BI Dashboards"]

    J --> K["Player Performance"]
    J --> L["Market Intelligence"]
    J --> M["Talent Scouting"]

    style A fill:#006233,color:#fff
    style H fill:#C1272D,color:#fff
    style J fill:#F2C811,color:#222
    style F fill:#e2e8f0,color:#222
```

The architecture follows a structured Business Intelligence
pipeline, from data acquisition and transformation to analytical
reporting and decision support.

---

## 05. Technology Stack

| Technology | Purpose |
|---|---|
| Transfermarkt | Football data source |
| CSV / DuckDB | Source data storage |
| SQL Server | Data Warehouse and staging |
| SQL | Data manipulation and validation |
| Pentaho PDI | ETL development and orchestration |
| KNIME | ETL development and benchmarking |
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

The exact dataset version, available columns and historical
coverage will be documented after data profiling.

Raw datasets are not stored in this repository.

---

## 07. Data Warehouse Design

The proposed Data Warehouse is based on a **Fact Constellation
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
| FactMatchClub | One club per match — optional | Match count and available minutes |

Historical club attribution will be added to valuation records
only when supported by reliable source data.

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

## 09. Pentaho vs. KNIME Benchmark

A comparative benchmark will be conducted to evaluate both
ETL platforms under equivalent experimental conditions.

| Evaluation Criterion | Weight |
|---|---:|
| Data quality and output accuracy | 30% |
| Execution time and throughput | 25% |
| Design and maintainability | 20% |
| Reproducibility and error handling | 15% |
| Installation and SQL compatibility | 10% |

### Experimental Protocol

- Use identical datasets and transformations.
- Test equivalent SQL loading operations.
- Evaluate samples of 10,000 and 100,000 rows, when available.
- Perform three measured executions per scenario after warm-up.
- Compare median execution times and output consistency.

### Benchmark Results

| Metric | Pentaho | KNIME |
|---|---|---|
| Execution time | Pending | Pending |
| Throughput | Pending | Pending |
| Data quality | Pending | Pending |
| Reproducibility | Pending | Pending |
| Final score | Pending | Pending |

The final ETL solution will be selected based on measured
results rather than theoretical assumptions.

---

## 10. Key Performance Indicators

| KPI | Description |
|---|---|
| Tracked Players | Distinct number of identified players |
| Total Minutes | Cumulative playing time |
| Appearances | Number of match appearances |
| Total Goals | Goals scored |
| Total Assists | Assists recorded |
| Goals per 90 | Goals normalized per 90 minutes |
| Assists per 90 | Assists normalized per 90 minutes |
| Market Value | Latest known valuation at the selected date |
| Market Value Growth | Percentage change in market valuation |
| Young Talents | Players under a configurable age threshold |
| Minutes per Match | Average playing time per appearance |

Market valuations will not be summed across historical dates.
Performance ratios will exclude invalid or zero playing time.

---

## 11. Power BI Dashboard

The analytical platform will provide four complementary
dashboard pages.

### Global Overview

- Global player statistics.
- Geographical distribution across Europe.
- Distribution by league, club and position.
- Interactive season and citizenship filters.

### Player Performance

- Playing time and appearances.
- Goals and assists.
- Performance per 90 minutes.
- Seasonal performance evolution.
- Player and competition comparisons.

### Market Intelligence & Talent Potential

- Historical market value evolution.
- Market value growth.
- Age versus market value analysis.
- Young talent identification.
- Player valuation rankings.

### Individual Player Profile

- Player identity and characteristics.
- Club and competition information.
- Performance history.
- Market valuation history.
- Scouting identification criteria.
- Data freshness information.

Dashboard screenshots will be added as development progresses.

---

## 12. Repository Structure

```text
moroccan-talent-intelligence/
│
├── assets/
│
├── benchmark/
│   ├── results/
│   └── README.md
│
├── bi/
│   ├── dashboards/
│   ├── dax/
│   └── screenshots/
│
├── data/
│   ├── raw/
│   ├── processed/
│   ├── reference/
│   └── README.md
│
├── docs/
│   ├── architecture/
│   ├── data_dictionary/
│   ├── presentation/
│   └── reports/
│
├── etl/
│   ├── pentaho/
│   │   ├── jobs/
│   │   └── transformations/
│   └── knime/
│       └── workflows/
│
├── sql/
│   ├── staging/
│   ├── dimensions/
│   ├── facts/
│   ├── views/
│   └── validation/
│
├── tests/
├── .gitignore
└── README.md
```

---

## 13. Project Roadmap

### Phase 01 — Data Warehouse Design

- [ ] Data source profiling
- [ ] Business requirements analysis
- [ ] Dimensional modeling
- [ ] Data dictionary
- [ ] SQL Server database creation

### Phase 02 — ETL Benchmark

- [ ] Pentaho prototype
- [ ] KNIME prototype
- [ ] Experimental benchmark
- [ ] Performance evaluation
- [ ] ETL platform selection

### Phase 03 — ETL Implementation

- [ ] Data extraction
- [ ] Staging area implementation
- [ ] Data cleaning and transformation
- [ ] Dimension loading
- [ ] Fact table loading
- [ ] Data quality validation

### Phase 04 — Business Intelligence

- [ ] Power BI integration
- [ ] Semantic model creation
- [ ] DAX measures
- [ ] Interactive dashboard development
- [ ] KPI validation against SQL

### Phase 05 — Final Delivery

- [ ] Technical documentation
- [ ] Final project report
- [ ] Dashboard demonstration
- [ ] Project presentation

---

## 14. Getting Started

### Prerequisites

- Git
- SQL Server
- SQL Server Management Studio
- Pentaho Data Integration
- KNIME Analytics Platform
- Power BI Desktop

### Clone the Repository

```bash
git clone https://github.com/ijlal-sellak/moroccan-talent-intelligence.git

cd moroccan-talent-intelligence
```

### Dataset Preparation

Download the dataset from the official public source and
place the required files inside:

```text
data/raw/
```

Database credentials and local connection parameters must
not be committed to the repository.

Detailed installation and execution instructions will be
provided as the implementation progresses.

---

## 15. Data Quality & Validation

The project will implement validation procedures to ensure:

- Primary key uniqueness.
- Foreign key integrity.
- Duplicate detection.
- Missing value management.
- Source-to-target reconciliation.
- Consistency between SQL and Power BI measures.
- Reproducibility of ETL workflows.
- Traceability of source data and processing batches.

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
- [Pentaho Data Integration](https://docs.pentaho.com/pdia-data-integration)
- [KNIME Documentation](https://docs.knime.com/)
- [Microsoft Power BI](https://learn.microsoft.com/power-bi/)

---

<div align="center">

**MOROCCAN TALENT INTELLIGENCE**

*From Football Data to Strategic Insights.*

Business Intelligence Project | 2026–2027

🇲🇦

</div>
