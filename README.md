# Munich Airbnb — Spatial Pricing, Supply & Demand Insights

![Python](https://shields.io)
![PostgreSQL](https://shields.io)
![Pandas](https://shields.io)
![Jupyter](https://shields.io)
![Inside Airbnb](https://shields.io)

## 1. Project Overview

This project analyzes the short-term rental market in **Munich, Germany** through an end-to-end data pipeline—from raw CSV ingestion and relational PostgreSQL modeling to exploratory data analysis (EDA) and visual storytelling.

Combining **PostgreSQL**, **SQLAlchemy**, **Pandas**, **Matplotlib**, and **Seaborn**, the study examines how geographical location (city centre vs. outer districts such as **Hadern**), room types, pricing tiers, and minimum-stay rules shape supply density and booking demand.

### Business Objective

Provide actionable market intelligence for:
* **Hosts & Property Managers:** Optimize nightly rates and minimum-stay settings across central vs. peripheral Munich districts.
* **Market & Hospitality Analysts:** Benchmark supply density, seasonal Oktoberfest price effects, and commercial multi-listing hosts.
* **Travellers & Urban Researchers:** Compare price-to-location trade-offs across Munich neighborhoods.

---

## 2. Research Questions

* **RQ 1 (Spatial Supply & Pricing):** How strongly do geographical location (city centre vs. outer districts like Hadern) and accommodation type (`room_type`) influence nightly price levels and listing density in Munich?
* **RQ 2 (Booking Demand Drivers):** Which listing attributes (price segment, room type, location, and minimum-night rules) correlate most strongly with monthly review velocity (`reviews_per_month` and `number_of_reviews`)?
* **Supporting SQL Benchmarks (`queries.sql`):** How do private single-listing hosts differ from commercial multi-listing operators, and how does Hadern rank against Munich's top-reviewed districts?

---

## 3. Data Source & Temporal Scope

The dataset was obtained from [Inside Airbnb](https://insideairbnb.com "Inside Airbnb Get the Data"), an independent project publishing open data on short-term rentals under the Creative Commons Attribution 4.0 International License (CC BY 4.0).

* **Location:** Munich, Bavaria, Germany (`listings.csv`)
* **Records & Attributes:** 7,493 listings across 19 features
* **Snapshot Date:** September 2026 (coinciding with Munich's Oktoberfest season)
* **Review History Span:** November 2012 – September 2026 (plus 365-day forward calendar availability)

---

## 4. End-to-End Workflow

```mermaid
flowchart TD
    A[Inside Airbnb CSV] --> B[PostgreSQL Schema Creation]
    B --> C[Normalized 4-Table Load]
    C --> D[SQL JOIN Extraction]
    D --> E[EDA & MAR Missingness Diagnosis]
    E --> F[Data Cleaning & Imputation]
    F --> G[Save listings_cleaned in PostgreSQL]
    G --> H[Analytical SQL Queries]
    G --> I[Heatmaps & Figures in Python]
    I --> J[Executive Presentation]
```

### Pipeline Stages
1. **Schema & Ingestion (`schema.sql` + Python):** Builds 4 normalized tables in `airbnb_munich` and loads deduplicated records via `SQLAlchemy` and `psycopg2`.
2. **Quality & Missingness Diagnosis (`msno` & MAR Tests):** Identifies 100% empty `neighbourhood_group`, 32.2% missing prices (87.1% linked to zero availability), and 21.3% missing review dates (100% tied to zero lifetime reviews).
3. **Cleaning & Materialization:** Imputes missing prices using district + room-type medians (with room-type median fallback), fills unreviewed `reviews_per_month` with `0`, imputes missing `minimum_nights` via median, and writes the clean table `listings_cleaned` back to PostgreSQL.
4. **SQL & Visual Analysis (`queries.sql` & `eda1.ipynb`):** Executes 6 analytical queries (CTEs, window functions, `PERCENTILE_CONT` medians) and generates geospatial, correlation, and pivot heatmaps.

---

## 5. Relational Database Architecture

The PostgreSQL database `airbnb_munich` separates raw data into four normalized tables plus one materialized analytical table:

* **`neighbourhoods`:** Unique Munich districts (`neighbourhood_id` SERIAL PK, `neighbourhood_name` UNIQUE).
* **`hosts`:** Unique host profiles and portfolio sizes (`host_id` BIGINT PK, `host_profile_id`, `host_name`, `calculated_host_listings_count`).
* **`listings`:** Core accommodation attributes (`id` BIGINT PK, `host_id` FK, `neighbourhood_id` FK, `latitude`, `longitude`, `room_type`, `price`, `minimum_nights`, `availability_365`, `license`).
* **`reviews_summary`:** 1:1 review metrics (`listing_id` PK/FK, `number_of_reviews`, `last_review`, `reviews_per_month`, `number_of_reviews_ltm`).
* **`listings_cleaned`:** Flattened, 100% imputed analytical table used directly by `eda1.ipynb` for visualizations.

*(Tip: Export your pgAdmin ERD screenshot as `images/erd.png` and embed it here via `![Munich Airbnb ERD](images/erd.png)`.)*

---

## 6. Key Analytical Findings

### RQ 1 — Spatial Supply & Pricing
* **Extreme Core Concentration:** Hexbin density maps show heavy listing clusters in central districts (*Ludwigsvorstadt-Isarvorstadt*, *Maxvorstadt*, *Altstadt-Lehel*), tapering off sharply toward outer districts like **Hadern**.
* **Strong Center-to-Periphery Price Gradient:** Overall median nightly price sits at **204 EUR** (mean **305 EUR**, driven by Oktoberfest luxury outliers up to **79,600 EUR**). Central districts command substantial location premiums over Hadern.
* **Location vs. Room Type Interaction:** While *Entire home/apt* and *Hotel rooms* cost 2×–3× more than *Private* or *Shared rooms*, a *Private room* in top central districts approaches the median nightly rate of an *Entire apartment* in outer districts like Hadern.

### RQ 2 — Booking Demand Drivers
* **Short-Stay Velocity:** Listings allowing **1–3 night** minimum stays generate **5× to 7× higher** monthly review rates than **30+ night** long-term rentals restricted by Munich's short-term housing rules.
* **Price-Segment Sweet Spot:** Spearman correlation confirms a negative relationship between price/minimum nights and monthly review frequency—**Budget (< 120 EUR)** and **Mid-Range (120–250 EUR)** listings achieve the highest booking turnover.

---

## 7. Tech Stack & Skills

* **Database & SQL:** PostgreSQL, pgAdmin 4, SQLAlchemy, `psycopg2`, `JOIN`s, `CASE WHEN`, CTEs (`WITH`), Window Functions (`RANK() OVER`, `SUM() OVER`), `PERCENTILE_CONT(0.5)`.
* **Python & Visualization:** Python 3.12, Pandas, NumPy, Matplotlib, Seaborn, `missingno`, Jupyter Notebook.

---

## 8. Repository Structure

```text
project-munich-airbnb/
├── data/
│   └── listings.csv                       # Inside Airbnb Munich raw dataset
├── images/
│   └── erd.png                            # pgAdmin Entity-Relationship Diagram
├── notebooks/
│   └── eda1.ipynb                         # Data loading, MAR cleaning & RQ visualizations
├── presentation/
│   └── Munich_Airbnb_Market_Analysis.pptx # 8-slide executive presentation
├── sql/
│   ├── schema.sql                         # PostgreSQL 4-table normalized DDL
│   └── queries.sql                        # 6 analytical SQL queries (RQ1, RQ2, Hosts, Hadern)
├── requirements.txt
└── README.md
```

---

## 9. Setup & Reproducibility

1. **Clone & install dependencies:**
   ```bash
   git clone <your-repo-url>
   cd project-munich-airbnb
   pip install -r requirements.txt
   ```
2. **Create PostgreSQL database:** Create an empty database named `airbnb_munich` in pgAdmin 4 or `psql` and update your connection credentials in `notebooks/eda1.ipynb`.
3. **Run the notebook (`notebooks/eda1.ipynb`):** Execute **Restart & Run All** to build the schema from `schema.sql`, populate the 4 normalized tables, perform MAR-guided cleaning, materialize `listings_cleaned`, and render all figures.
4. **Explore standalone SQL queries:** Open `sql/queries.sql` in pgAdmin's Query Tool connected to `airbnb_munich` to inspect all 6 analytical queries.

---

## 10. Limitations & Future Improvements

* **Limitations:** Single September snapshot reflects Oktoberfest peak pricing; `reviews_per_month` acts as a proxy rather than confirmed occupancy; 32.2% of prices were imputed via group medians.
* **Future Improvements:** Merge multiple quarterly snapshots to isolate seasonal event spikes; evaluate commercial multi-listing hosts against Munich's *Zweckentfremdungssatzung*; train a machine-learning regression model to predict optimal nightly rates.
