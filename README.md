# Nifty 50 Stock Data Pipeline (GCP + Terraform)

## Overview

This project implements a **serverless data ingestion pipeline** that retrieves stock data for selected **Nifty 50 companies** and stores the results in **BigQuery** for analysis.

The pipeline collects **closing price and trading volume** for:

* RELIANCE
* TCS
* INFY

The ingestion logic is written in **Python**, packaged into a **Docker container**, executed using **Cloud Run Jobs**, and the infrastructure is provisioned through **Terraform (Infrastructure as Code)**.

The architecture is designed to be **fully serverless, automated, and reproducible**.

---

# Architecture

```
                 +----------------------+
                 |    Yahoo Finance     |
                 |      (yfinance)      |
                 +----------+-----------+
                            |
                            v
                 +----------------------+
                 |     Cloud Run Job    |
                 |   Docker Container   |
                 +----------+-----------+
                            |
                            v
                 +-----------------------+
                 |       BigQuery        |
                 |stock_data.daily_prices|
                 +-----------------------+
                            ^
                            |
                 +----------------------+
                 |    Cloud Scheduler   |
                 |  Automated Trigger   |
                 +----------------------+
```

Infrastructure resources are managed using **Terraform**.

---

# Technologies Used

| Component              | Technology           |
| ---------------------- | -------------------- |
| Data Fetching          | Python + yfinance    |
| Containerization       | Docker               |
| Serverless Compute     | Cloud Run Jobs       |
| Data Warehouse         | BigQuery             |
| Infrastructure as Code | Terraform            |
| Scheduling             | Cloud Scheduler      |
| Authentication         | GCP Service Accounts |

---

# Data Schema

BigQuery table:

```
stock_data.daily_prices
```

| Column          | Type      | Description                                   |
| --------------- | --------- | --------------------------------------------- |
| timestamp       | TIMESTAMP | Time when the pipeline execution occurred     |
| ticker          | STRING    | Stock symbol                                  |
| close_price     | FLOAT     | Closing stock price                           |
| volume          | INTEGER   | Trading volume                                |
| pipeline_run_id | STRING    | Unique identifier for each pipeline execution |

The `pipeline_run_id` enables grouping and tracing records produced during the same pipeline execution.

---

# Repository Structure

```
.
├── app
│   ├── main.py
│   ├── Dockerfile
│   └── requirements.txt
│
├── terraform
│   ├── provider.tf
│   ├── variables.tf
│   ├── terraform.tfvars.example
│   ├── bigquery.tf
│   ├── service_account.tf
│   ├── cloud_run_job.tf
│   └── cloud_scheduler.tf
│
├── README.md
└── .gitignore
```

---

# Pipeline Workflow

The ingestion pipeline performs the following steps:

```
1. Fetch stock data from Yahoo Finance
2. Transform results into a structured DataFrame
3. Add metadata (timestamp + pipeline_run_id)
4. Load data into BigQuery
```

Execution occurs inside a **Cloud Run Job container**.

---

# Infrastructure Provisioning

Terraform provisions the following resources:

* BigQuery Dataset
* BigQuery Table (partitioned)
* Service Account
* IAM Roles
  * BigQuery Data Editor
  * BigQuery Job User
  * Cloud Run Invoker
* Cloud Run Job
* Cloud Scheduler trigger

Terraform workflow:

```
Terraform
   ↓
GCP Infrastructure
   ↓
Cloud Run Job
   ↓
BigQuery
```

---

# IAM and Security Design

A dedicated **service account** is used for the pipeline.

The following roles are assigned:

| Role                 | Purpose                                   |
| -------------------- | ----------------------------------------- |
| BigQuery Data Editor | Allows writing records into BigQuery      |
| BigQuery Job User    | Allows creating BigQuery load jobs        |
| Cloud Run Invoker    | Allows Cloud Scheduler to trigger the job |

This approach follows the **principle of least privilege**, granting only the permissions required.

---

# Running the Project Locally

## 1 Clone the Repository

```
git clone <repository-url>
cd nifty50-bigquery-pipeline
```

---

## 2 Create Python Environment

```
python -m venv venv
source venv/bin/activate
pip install -r app/requirements.txt
```

---

## 3 Authenticate with Google Cloud

Install the Google Cloud SDK and run:

```
gcloud auth login
gcloud auth application-default login
```

Set the active project:

```
gcloud config set project YOUR_PROJECT_ID
```

---

## 4 Run the Script

```
python app/main.py
```

Verify records appear in BigQuery.

---

# Running with Docker

## Build the Container

```
docker build -t nifty-stock-job ./app
```

---

## Run Container Locally

```
docker run \
-v ~/.config/gcloud:/root/.config/gcloud \
-e GOOGLE_APPLICATION_CREDENTIALS=/root/.config/gcloud/application_default_credentials.json \
-e GOOGLE_CLOUD_PROJECT=YOUR_PROJECT_ID \
nifty-stock-job
```

---

# Deploying Infrastructure with Terraform

Navigate to the Terraform directory:

```
cd terraform
```

---

## Configure Variables

Copy the example file:

```
cp terraform.tfvars.example terraform.tfvars
```

Edit the file and set your project ID:

```
project_id = "your-gcp-project-id"
```

---

## Initialize Terraform

```
terraform init
```

---

## Deploy Infrastructure

```
terraform apply
```

This creates:

* BigQuery dataset
* BigQuery table
* Service account
* IAM permissions
* Cloud Run Job
* Cloud Scheduler job

---

# Building and Pushing the Docker Image

Tag the image:

```
docker tag nifty-stock-job \
us-central1-docker.pkg.dev/PROJECT_ID/stock-repo/nifty-stock-job
```

Push the image:

```
docker push \
us-central1-docker.pkg.dev/PROJECT_ID/stock-repo/nifty-stock-job
```

---

# Running the Pipeline

Execute the Cloud Run job manually:

```
gcloud run jobs execute nifty-stock-job --region us-central1
```

Verify data in BigQuery:

```
SELECT *
FROM `PROJECT_ID.stock_data.daily_prices`
ORDER BY timestamp DESC
```

---

# Reproducing the Project on Another Machine

Install the following tools:

* Python
* Docker
* Terraform
* Google Cloud SDK

Then run:

```
git clone <repo>
cd project
```

Authenticate with GCP:

```
gcloud auth login
gcloud auth application-default login
```

Configure Terraform variables:

```
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit the project ID, then deploy:

```
terraform init
terraform apply
```

Build and push the container:

```
docker build
docker push
```

Execute the pipeline:

```
gcloud run jobs execute nifty-stock-job
```

---

# Improvements Beyond the Original Requirements

The original case study required:

* Python script fetching stock data
* Docker container
* Cloud Run execution
* BigQuery storage
* Terraform infrastructure

This implementation adds several **production-oriented improvements**.

---

## BigQuery Table Partitioning

The BigQuery table is **partitioned by the timestamp column**.

Benefits:

* reduced query cost
* faster query performance
* efficient storage for time-series data

Example query:

```
SELECT *
FROM stock_data.daily_prices
WHERE DATE(timestamp) = CURRENT_DATE()
```

---

## Automated Pipeline Execution

A **Cloud Scheduler job** automatically triggers the Cloud Run job.

```
Cloud Scheduler
      ↓
Cloud Run Job
      ↓
BigQuery
```

This removes the need for manual pipeline execution.

---

## Pipeline Execution Metadata

Each pipeline execution generates a unique **pipeline_run_id**.

This allows:

* tracking ingestion runs
* debugging pipeline issues
* grouping records produced during a run

---

# Summary

This project demonstrates how to build a **serverless data ingestion pipeline** using modern cloud-native technologies.

Key features include:

* containerized ingestion
* infrastructure as code
* serverless execution
* automated scheduling
* optimized warehouse design

The architecture is scalable, reproducible, and easily extendable for additional data sources.