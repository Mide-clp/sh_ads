# Analytics Dashboard - Flask Web Application

A modern, responsive web application for exploring and analyzing advertising performance data. Built with Flask, Bootstrap, and PostgreSQL.

## Features

- **Interactive SQL Query Tool**: Execute custom SQL queries and view results in real-time
- **Analytics Dashboard**: Pre-built reports and key performance indicators
- **Database Schema Explorer**: View table structures and relationships
- **Responsive Design**: Works on desktop, tablet, and mobile devices
- **Modern UI**: Clean, professional interface with Bootstrap 5

## Pages

### 1. Home Page (`/`)
- Welcome screen with overview of available features
- Quick access to main sections
- Example queries and usage tips

### 2. Analytics Dashboard (`/dashboard`)
- Key performance metrics (spend, revenue, clicks, impressions)
- Campaign performance comparison
- Platform performance analysis
- Recent performance trends
- Quick action buttons for common queries

### 3. Query Tool (`/query`)
- SQL query editor with syntax highlighting
- Query examples and templates
- Results display with pagination
- Export functionality
- Keyboard shortcuts (Ctrl+Enter to execute, Ctrl+Shift+C to clear)

### 4. Database Tables (`/tables`)
- Complete table schema information
- Row counts and table descriptions
- Quick query buttons for each table
- Data flow visualization

## Setup Instructions

### Prerequisites
- Python 3.8 or higher
- pip (Python package installer)
- PostgreSQL database server
- Access to a PostgreSQL database with your analytics data

### Installation

1. **Navigate to the app directory:**
   ```bash
   cd app
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Set up environment variables:**
   ```bash
   
   # Edit the .env file with your database credentials
   nano .env
   ```

4. **Configure your .env file:**
   ```env
   # Database Configuration
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=your_analytics_database
   DB_USER=your_username
   DB_PASSWORD=your_password
   
   # Flask Configuration
   FLASK_SECRET_KEY=your-secret-key-here-change-in-production
   FLASK_ENV=development
   FLASK_DEBUG=True
   
   # Application Configuration
   APP_HOST=0.0.0.0
   APP_PORT=5000
   OPENAI_API_KEY=your_key
   ```

5. **Run the application:**
   ```bash
   python app.py
   ```

6. **Access the application:**
   - Open your web browser
   - Navigate to `http://localhost:5000`

## Database Configuration

The application expects a PostgreSQL database with the following tables:

### fct__client_engagement
Main fact table containing daily advertising metrics:
- date, platform, account, campaign, country, device
- spend, clicks, impressions, conversions, revenue
- ctr_percentage, cpc, cpm, conversion_rate, cost_per_conversion, return_on_adspend

### ads_performance_30day_comparison
Analytics data mart with period-over-period analysis:
- Daily metrics and 30-day aggregations
- Percentage changes and trend indicators
- Performance comparison data

## Environment Variables

| Variable | Description      | Default              |
|----------|------------------|----------------------|
| `DB_HOST` | PostgreSQL host  | localhost            |
| `DB_PORT` | PostgreSQL port  | 5432                 |
| `DB_NAME` | Database name    | analytics_db         |
| `DB_USER` | Database username | your_username        |
| `DB_PASSWORD` | Database password | your_password        |
| `FLASK_SECRET_KEY` | Flask secret key | your-secret-key-here |
| `FLASK_ENV` | Flask environment | development          |
| `FLASK_DEBUG` | Debug mode       | True                 |
| `APP_HOST` | Application host | 0.0.0.0              |
| `APP_PORT` | Application port | 5000                 |
| `OPENAI_API_KEY` | Open API key   | key                  |

