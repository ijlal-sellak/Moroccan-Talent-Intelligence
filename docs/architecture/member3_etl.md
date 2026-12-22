# Architecture ETL membre 3

```mermaid
flowchart LR
    CSV[CSV Transfermarkt immuables] --> E[01 Extraction : chemins, schémas, hashes]
    E --> Q[02 Data Quality : normaliser et valider]
    Q --> T[Transformations : Maroc, Europe, dates, grains]
    T --> D[03 Dimensions : Joueur, Club, Competition, Date, Saison]
    D --> P[04 FactPerformance : cinq clés de dimensions]
    D --> V[05 FactValorisation : Joueur et Date seulement]
    P --> C[06 Validation : volumes, clés, mesures]
    V --> C
    E --> R[Rejets et fichiers absents]
    Q --> R
    P --> R
    V --> R
    R --> A[Rapports DQ, manifeste et correction contrôlée]
    C --> A
    C --> G{DDL validé et chargement autorisé ?}
    G -->|oui| SQL[SQL Server : transaction, dimensions puis faits]
    G -->|non| REF[Références hors base par clés métier]
    SQL --> BI[Power BI]
```

Les flèches dimensions → faits représentent la résolution des clés. DimClub, DimCompetition et DimSaison ne sont jamais des relations de FactValorisation. Le chemin SQL est un contrat futur, non exécuté. Les références Python et les sorties KNIME devront être comparées sur les mêmes sources et le même périmètre avant autorisation de chargement.
