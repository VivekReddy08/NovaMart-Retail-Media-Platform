# NovaMart Retail Media Data Platform

An end-to-end cloud data engineering platform built on Google Cloud to simulate a modern retail media analytics environment.

NovaMart processes customer, product, transaction, campaign, and digital behavioral data through a production-style **Bronze → Silver → Gold** architecture in BigQuery. The platform includes automated ingestion, transformation, data quality validation, business analytics views, containerized execution, scheduling, metadata tracking, and failure monitoring.

---

## Architecture

![NovaMart Retail Media Data Platform Architecture](docs/images/novamart-architecture.svg)


```text
Synthetic Retail Data
        |
        v
Python Data Generation
        |
        v
Parquet Files
        |
        v
Google Cloud Storage
        |
        v
+-----------------------+
| BigQuery Bronze Layer |
| Raw ingestion         |
+-----------------------+
        |
        v
+-----------------------+
| BigQuery Silver Layer |
| Clean + Transform     |
+-----------------------+
        |
        v
+-----------------------+
| BigQuery Gold Layer   |
| Business Models       |
+-----------------------+
        |
        v
+-----------------------+
| Analytics / BI Views  |
| KPIs + Insights       |
+-----------------------+
        |
        v
BI / Reporting Consumers
```

The complete pipeline is containerized with Docker and executed using **Cloud Run Jobs**. **Cloud Scheduler** triggers the production job daily, while **Cloud Monitoring** provides failure alerting.

---

## Technology Stack

| Area | Technologies |
|---|---|
| Cloud Platform | Google Cloud Platform |
| Programming | Python, Bash |
| Data Warehouse | BigQuery |
| Object Storage | Google Cloud Storage |
| Data Format | Parquet |
| Data Processing | SQL, Python |
| Containerization | Docker |
| Container Registry | Artifact Registry |
| Compute / Execution | Cloud Run Jobs |
| Orchestration | Cloud Scheduler |
| Monitoring | Google Cloud Monitoring |
| Data Quality | SQL validation framework |
| Version Control | Git |

---

## Data Sources

The project generates synthetic datasets representing a retail and retail-media ecosystem.

### Customers
Customer profiles and segmentation attributes.

### Products
Product catalog, brands, categories, and pricing information.

### Transactions
Retail purchase activity used for revenue, profitability, and customer analytics.

### Campaigns
Retail media campaign configuration, budgets, channels, and performance attributes.

### Campaign Events
Advertising interactions including impressions, clicks, and conversions.

### Web Events
Digital behavioral events such as:

- product views
- searches
- wishlist activity
- add-to-cart events
- checkout events
- purchases

---

## Medallion Data Architecture

### Bronze Layer

The Bronze layer stores raw source data ingested into BigQuery.

The pipeline loads generated Parquet datasets into raw BigQuery tables while preserving the source-level structure.

```text
Generated Parquet
      ↓
Cloud Storage
      ↓
BigQuery Bronze
```

---

### Silver Layer

The Silver layer performs cleaning, standardization, type handling, and transformation.

Silver models include:

```text
campaign_events
campaigns
customers
products
transactions
web_events
```

These tables provide trusted datasets for downstream analytical modeling.

---

### Gold Layer

The Gold layer converts the cleaned datasets into business-oriented analytical models.

Implemented Gold models include:

```text
audience_features
campaign_performance
category_performance
customer_360
funnel_performance
product_performance
```

These models support customer analytics, campaign measurement, merchandising insights, and digital funnel analysis.

---

## Analytics & BI Layer

The pipeline automatically refreshes analytical views after the Gold transformations complete.

### Executive KPIs

`vw_executive_kpis`

Provides a consolidated executive view of metrics including:

- revenue
- profit
- units sold
- transactions
- customers
- campaign-attributed revenue
- impressions
- clicks
- conversions
- click-through rate
- conversion rate
- return on ad spend
- digital funnel activity

### Channel Performance

`vw_channel_performance`

Compares retail-media channels using:

- campaign count
- budget
- attributed revenue
- impressions
- clicks
- conversions
- CTR
- conversion rate
- ROAS
- cost per click
- cost per conversion
- customers reached

### Audience Insights

`vw_audience_insights`

Segments customers into actionable audiences and measures:

- customer count
- average spend
- total spend
- profitability
- transaction behavior
- order value
- digital engagement
- intent
- campaign engagement
- conversion performance

Example audience segments include:

```text
Premium Audience
Conversion Audience
Standard Audience
Reactivation Audience
Retargeting Audience
```

### Product Category Performance

`vw_product_category_performance`

Provides category-level merchandising and digital funnel metrics including:

- revenue
- profit
- profit margin
- units sold
- product views
- searches
- wishlist events
- add-to-cart events
- checkout activity
- purchases
- web conversion

### Product Insights

`vw_product_insights`

Provides product-level performance analysis across:

- transactions
- units sold
- revenue
- profit
- profit margin
- product views
- digital purchases
- conversion rate

---

## Automated Pipeline

The main orchestration script is:

```text
scripts/run_pipeline.sh
```

The production flow executes:

```text
STEP 1  → Bronze Ingestion
STEP 2  → Silver Transformations
STEP 3  → Gold Transformations
STEP 4  → Pipeline Validation
STEP 5  → Data Quality Validation
STEP 6  → Analytics / BI View Refresh
```

Only after all stages complete successfully is the run recorded as successful.

---

## Data Quality

Data quality validation is implemented through:

```text
tests/data_quality.sql
scripts/run_data_quality.sh
```

The checks validate critical assumptions across the transformed datasets before the pipeline completes.

A failed validation causes the pipeline to terminate with a non-zero exit code.

This allows Cloud Run and Cloud Monitoring to recognize unsuccessful executions.

---

## Pipeline Run Metadata

Every production run writes operational metadata to:

```text
retail_metadata.pipeline_runs
```

Tracked information includes:

```text
run_id
pipeline_name
start_time
end_time
duration_seconds
status
log_file
project_id
environment
triggered_by
```

Both successful and failed executions are recorded, providing an operational audit trail.

---

## Failure Handling

The pipeline implements centralized shell error handling.

When a processing step fails:

```text
Pipeline Error
      ↓
Failure Handler
      ↓
FAILED Metadata Record
      ↓
Non-Zero Exit Code
      ↓
Cloud Run Failure
      ↓
Cloud Monitoring Alert
```

This provides observability across scheduled production executions.

---

## Containerization

The pipeline is packaged using Docker.

```text
Dockerfile
```

The container includes the SQL transformations, orchestration scripts, and data-quality tests required to execute the platform.

Images are stored in Google Artifact Registry.

Example deployment architecture:

```text
Source Code
    ↓
Cloud Build
    ↓
Docker Image
    ↓
Artifact Registry
    ↓
Cloud Run Job
```

---

## Scheduling

The Cloud Run pipeline is triggered through Cloud Scheduler.

Production schedule:

```text
Daily at 8:00 AM
America/Chicago
```

The scheduler invokes the Cloud Run Job using a dedicated service account.

---

## Monitoring & Alerting

Cloud Monitoring tracks Cloud Run Job execution failures.

The monitoring configuration is maintained under:

```text
infra/monitoring/cloud_run_failure_policy.json
```

A failed scheduled execution can trigger the configured email notification channel.

---

## Repository Structure

```text
retail-media-platform/
│
├── Dockerfile
├── requirements.txt
├── .dockerignore
├── .gitignore
│
├── infra/
│   └── monitoring/
│       └── cloud_run_failure_policy.json
│
├── scripts/
│   ├── run_pipeline.sh
│   └── run_data_quality.sh
│
├── sql/
│   ├── silver/
│   │   ├── campaign_events.sql
│   │   ├── campaigns.sql
│   │   ├── customers.sql
│   │   ├── products.sql
│   │   ├── transactions.sql
│   │   └── web_events.sql
│   │
│   ├── gold/
│   │   ├── audience_features.sql
│   │   ├── campaign_performance.sql
│   │   ├── category_performance.sql
│   │   ├── customer_360.sql
│   │   ├── funnel_performance.sql
│   │   └── product_performance.sql
│   │
│   └── analytics/
│       ├── audience_insights.sql
│       ├── channel_performance.sql
│       ├── executive_kpis.sql
│       ├── product_category_performance.sql
│       └── product_insights.sql
│
├── src/
│   └── data_generation/
│       ├── generate_campaign_events.py
│       ├── generate_campaigns.py
│       ├── generate_customers.py
│       ├── generate_products.py
│       ├── generate_transactions.py
│       ├── generate_web_events.py
│       └── validate_all.py
│
└── tests/
    └── data_quality.sql
```

---

## Business Use Cases

The platform supports several retail and retail-media analytical use cases:

**Executive Performance Monitoring**  
Track revenue, profitability, customers, transactions, campaign performance, and digital conversion from a consolidated KPI layer.

**Retail Media Measurement**  
Measure impressions, clicks, conversions, CTR, ROAS, cost efficiency, and attributed revenue across advertising channels.

**Customer 360 Analytics**  
Combine purchase behavior, engagement signals, and campaign interactions to create unified customer features.

**Audience Segmentation**  
Identify premium, conversion-ready, retargeting, and reactivation audiences using behavioral and transactional signals.

**Product & Category Analytics**  
Analyze revenue, profitability, product demand, digital engagement, and conversion performance.

**Digital Funnel Analytics**  
Measure customer progression across product views, cart activity, checkout behavior, and purchases.

---

## Engineering Highlights

This project demonstrates:

- end-to-end cloud data pipeline development
- medallion architecture using BigQuery
- Python-based synthetic data engineering
- Parquet-based ingestion
- SQL transformation pipelines
- customer 360 modeling
- retail media attribution analytics
- behavioral funnel analytics
- automated data-quality validation
- pipeline metadata and audit logging
- centralized failure handling
- Docker containerization
- Artifact Registry image management
- serverless execution using Cloud Run Jobs
- scheduled orchestration using Cloud Scheduler
- IAM-based service-account execution
- production failure monitoring and email alerting
- analytics-ready BI views

---

## Project Status

The core NovaMart Retail Media Data Platform is fully implemented with:

```text
Data Generation        ✓
Cloud Storage          ✓
Bronze Ingestion       ✓
Silver Transformations ✓
Gold Models            ✓
Data Quality           ✓
Analytics / BI Views   ✓
Pipeline Metadata      ✓
Failure Handling       ✓
Docker                 ✓
Artifact Registry      ✓
Cloud Run Jobs         ✓
Cloud Scheduler        ✓
Cloud Monitoring       ✓
```

---

## Author

**VivekReddy08**

Built as an end-to-end cloud data engineering portfolio project demonstrating production-style retail media data processing and analytics on Google Cloud.
