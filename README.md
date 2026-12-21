# CitiBike Weather Data Engineering Pipeline

## 1. Project Overview

This project implements an end-to-end data engineering pipeline that integrates Citi Bike trip records with hourly weather observations from Open-Meteo.

The pipeline processes raw CSV and JSON data through Bronze, Silver, and Gold layers, applies data quality validation, isolates rejected records, enriches bike trips with weather information, and loads the resulting analytical data into PostgreSQL.

The main objective is to build a reliable, incremental, and reusable data pipeline that supports analytical queries and business insights.

## 2. Project Architecture

The pipeline follows a layered data architecture:

1. **Bronze Layer:** Stores the original source data.
2. **Silver Layer:** Cleans, standardizes, and validates trip and weather records.
3. **Quarantine Layer:** Isolates rejected records for inspection.
4. **Gold Layer:** Enriches ride-level records with hourly weather information.
5. **PostgreSQL Warehouse:** Stores the final analytical data using a Star Schema.

The pipeline uses New York local time (`America/New_York`) to align Citi Bike trips with hourly weather observations.

For the detailed architecture diagram, data flow, and component descriptions, see [`docs/architecture.md`](docs/architecture.md).

## 3. Data Sources

### Citi Bike Trip Data
- Format: CSV
- File: `202401-citibike-tripdata.csv`
- Contains ride identifiers, timestamps, station information, rideable types, and rider categories.

### Weather Data
- Provider: Open-Meteo
- Format: JSON
- File: `archive_nyc.json`
- Contains hourly temperature, precipitation, and wind speed observations.

## 4. Project Structure

```text
CitiBike-Weather-DataEngineering/
│
├── citibike_weather_pipeline/
│   ├── bronze/
│   ├── silver/
│   ├── gold/
│   ├── quarantine/
│   ├── logs/
│   └── state/
│
├── notebooks/
│   └── DE_Final_Project.ipynb
│
├── sql/
│   └── schema.sql
│
├── docs/
│   └── architecture.md
│
├── 202401-citibike-tripdata.csv
├── archive_nyc.json
├── .env
├── .env.example
├── .gitignore
├── README.md
└── requirements.txt
```

## 5. Technology Stack

- Python
- Pandas
- NumPy
- PostgreSQL
- SQLAlchemy
- Jupyter Notebook
- Matplotlib
- Open-Meteo API

## 6. Data Warehouse Design

The PostgreSQL warehouse follows a Star Schema design.

### Fact Table
`fact_ride_weather`

Grain: One row per Citi Bike ride.

Contains ride-level information, duration, weather measurements, and weather matching status.

### Dimension Tables
- `dim_date`: Date-related attributes.
- `dim_station`: Station information and geographic attributes.

The `sql/schema.sql` file provides read-only inspection queries for the existing warehouse structure.

## 7. Data Quality and Validation

The pipeline applies data quality checks to identify missing values, duplicate identifiers, invalid timestamps, invalid ride durations, and invalid weather records.

Rejected records are isolated in the Quarantine layer instead of being included in the valid analytical dataset.

### Validation Results

- Citi Bike source records: 1,888,085
- Valid bike records: 1,881,977
- Quarantined bike records: 6,108
- Valid weather records: 744
- Quarantined weather records: 0

## 8. Incremental Loading and Reliability

The pipeline uses a watermark-based incremental loading mechanism to identify newly available ride records.

Data is loaded into PostgreSQL through staging and upsert operations.

The following tests were successfully executed:

- **Incremental Load Test:** Confirmed that a simulated new ride was selected and passed through the PostgreSQL staging/upsert path.
- **Rollback Test:** Confirmed that the test transaction was rolled back without changing production records.
- **Idempotency Test:** Confirmed that a repeated pipeline run selected zero new rows and did not create duplicate records.

## 9. Business Analysis

Four main business questions are addressed through SQL queries executed in the main notebook:

1. How do ride volume and average duration differ between members and casual riders?
2. How do daily ride patterns relate to weather conditions?
3. Which stations have the highest number of starting rides?
4. What percentage of rides have matching weather observations?

### Key Results

- Total valid rides: **1,881,977**
- Member rides: **1,675,243**
- Casual rides: **206,734**
- Average member ride duration: **10.26 minutes**
- Average casual ride duration: **15.65 minutes**
- Top starting station: **W 21 St & 6 Ave**, with 8,320 rides.
- Weather matching coverage: **100%**

Detailed query results and visualizations are available in the main Jupyter Notebook.

## 10. Setup and Execution

### Prerequisites

- Python 3.10 or later
- PostgreSQL
- Jupyter Notebook or Visual Studio Code
- Required Python packages listed in `requirements.txt`

### Install Dependencies

```bash
pip install -r requirements.txt
```

### Configure Environment Variables

Create a `.env` file using `.env.example` as a template.

Set the PostgreSQL connection string:

```env
DATABASE_URL=postgresql+psycopg2://postgres:YOUR_PASSWORD@localhost:5432/citibike_weather
```

Replace `YOUR_PASSWORD` with your local PostgreSQL password.

### Run the Pipeline

1. Start the PostgreSQL service.
2. Ensure the `citibike_weather` database is available.
3. Open `notebooks/DE_Final_Project.ipynb`.
4. Configure the project paths and environment variables if required.
5. Execute the notebook cells in order.
6. Review the generated Bronze, Silver, Gold, Quarantine, and log outputs.
7. Verify the final warehouse tables and analytical results.

## 11. Important Notes

- The `.env` file must not be committed to version control.
- The `.env.example` file contains configuration placeholders only.
- The SQL schema inspection file does not modify or delete database records.
- The pipeline preserves existing warehouse records through incremental loading and upsert operations.

## 12. Conclusion

The project demonstrates an end-to-end data engineering workflow integrating multiple data formats, layered processing, data quality validation, weather enrichment, PostgreSQL dimensional modeling, incremental loading, and business-oriented analytical queries.