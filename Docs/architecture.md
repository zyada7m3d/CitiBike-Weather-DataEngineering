flowchart TD
    A["Citi Bike CSV"] --> B["Bronze: Raw CSV"]
    C["Open-Meteo Archive JSON"] --> D["Bronze: Raw JSON"]

    B --> E["Silver: Clean & Standardize Trips"]
    D --> F["Silver: Clean Hourly Weather"]

    E --> G["Trip Data Quality Rules"]
    F --> H["Weather Quality Rules"]

    G --> I{"Valid or Rejected?"}
    H --> J{"Valid or Rejected?"}

    I -->|Rejected| Q["Quarantine"]
    J -->|Rejected| Q

    I -->|Valid| K["Gold: Ride-Level Weather Enrichment"]
    J -->|Valid| K

    K --> L["Watermark-Based Incremental Selection"]
    L --> M["PostgreSQL Staging & Upsert"]
    M --> N["Star Schema: Fact + Date + Station"]
    N --> O["Business SQL Questions"]
    O --> P["Analysis Result Tables"]