# Analytics Platform - Complete Data Pipeline

A comprehensive analytics platform that provides end-to-end data processing, from raw data ingestion to interactive dashboards with AI-powered query capabilities.

## 🏗️ Architecture Overview
![App Dashboard](asset/app_dashboard.png)
![Data Warehouse Architecture](asset/data_warehouse.png)

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Data      │    │   n8n       │    │   Airbyte   │    │  Snowflake  │
│   Assets    │───▶│  Workflow   │───▶│   Cloud     │───▶│   Warehouse │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
                                                              │
┌─────────────┐    ┌─────────────┐    ┌─────────────┐        │
│   Flask     │    │     dbt     │    │   Analytics │        │
│    App      │◀───│Transformation│◀───│  Dashboard  │◀───────┘
└─────────────┘    └─────────────┘    └─────────────┘
```

## 📊 Data Model & Flow


## 🔄 Airbyte Integration

![Airbyte Setup](asset/airbyte.png)

## 🤖 n8n Workflow Automation

![n8n Workflow](asset/n8n.png)

## 📁 Project Structure

```
shadow_light/
├── app/                    # Flask web application
│   ├── app.py             # Main Flask application
│   ├── templates/         # HTML templates
│   ├── static/           # CSS, JS, images
│   ├── requirements.txt  # Python dependencies
│   └── README.md         # App documentation
├── dbt/                   # Data transformation layer
│   ├── models/           # dbt models (staging, warehouse, marts)
│   ├── seeds/            # Static data files
│   ├── tests/            # Data quality tests
│   └── dbt_project.yml   # dbt configuration
├── infra/                 # Infrastructure as Code
│   ├── snowflake.tf      # Snowflake resources
│   ├── airbyte.tf        # Airbyte connections
│   ├── providers.tf      # Terraform providers
│   └── README.md         # Infrastructure documentation
├── data/                  # Raw data files
│   └── ads_spend.csv     # Advertising spend data
├── asset/                 # Documentation assets
│   ├── data_warehouse.png
│   ├── data_model.png
│   └── ...
├── n8n_workflow.json      # n8n automation workflow
├── docker-compose.n8n.yml # n8n container setup
└── README.md             # This file
```

## 🚀 Quick Start

### Prerequisites

- **Docker** and **Docker Compose**
- **Terraform** (version >= 1.0)
- **Python** 3.8+
- **Snowflake** account
- **Airbyte Cloud** workspace
- **Supabase** PostgreSQL database

### 1. Infrastructure Setup

```bash
# Navigate to infrastructure directory
cd infra

# Initialize Terraform
terraform init

# Configure variables (copy example and update)
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your credentials

# Deploy infrastructure
terraform apply
```

### 2. Data Pipeline Setup

```bash
# Start n8n workflow automation
docker-compose -f docker-compose.n8n.yml up -d

# Access n8n at http://localhost:5678
# Import the n8n_workflow.json file
```

### 3. Data Transformation

```bash
# Navigate to dbt directory
cd dbt

# Install dbt dependencies
dbt deps

# Run data transformations
dbt run

# Run data quality tests
dbt test
```

### 4. Web Application

```bash
# Navigate to app directory
cd app

# Install dependencies
pip install -r requirements.txt

# Set up environment variables
cp env.example .env
# Edit .env with your database credentials

# Run the application
python app.py
```

## 📊 Data Flow

### 1. **Data Ingestion**
- Raw advertising spend data in `data/ads_spend.csv`
- n8n workflow processes and enriches the data
- Data loaded into Supabase PostgreSQL

### 2. **Data Integration**
- Airbyte syncs data from PostgreSQL to Snowflake
- Incremental syncs with cursor field `n8n_loaded_at`
- Data lands in Snowflake `RAW` schema

### 3. **Data Transformation**
- dbt models transform raw data into analytics-ready tables
- Staging → Warehouse → Marts architecture
- Data quality tests ensure data integrity

### 4. **Data Consumption**
- Flask web application provides interactive dashboard
- AI-powered query assistant for natural language queries
- Real-time analytics and reporting

## 🔧 Components

### **Flask Web Application** (`app/`)
- **Interactive Dashboard** with KPIs and visualizations
- **AI Query Assistant** using OpenAI for natural language queries
- **SQL Query Tool** for custom analysis
- **Database Schema Explorer** for table documentation
- **Security**: Restricted access to authorized tables only

### **dbt Data Transformation** (`dbt/`)
- **Staging Models**: Clean and standardize raw data
- **Warehouse Models**: Core business logic and aggregations
- **Mart Models**: Business-specific analytics tables
- **Data Quality Tests**: Automated validation and monitoring
- **Documentation**: Auto-generated data documentation

### **Infrastructure** (`infra/`)
- **Snowflake Data Warehouse**: Scalable cloud data warehouse
- **Airbyte Data Integration**: Automated data pipeline
- **PostgreSQL Source**: Supabase database for operational data
- **Security**: Role-based access control and SSL encryption

### **n8n Workflow** (`n8n_workflow.json`)
- **Data Processing**: Automated data enrichment and validation
- **File Operations**: Read/write operations on data files
- **Metadata Management**: Track execution and workflow information
- **Error Handling**: Robust error handling and notifications

## 📚 Documentation

- **[App Documentation](app/README.md)** - Flask application setup and usage
- **[Infrastructure Documentation](infra/README.md)** - Terraform infrastructure guide
- **[dbt Documentation](dbt/README.md)** - Data transformation documentation
- **[Infrastructure Summary](infra/INFRASTRUCTURE_SUMMARY.md)** - Technical infrastructure overview

---

**Note**: This is a production-ready analytics platform with enterprise-grade security, monitoring, and scalability features. For detailed setup instructions, refer to the component-specific README files.
