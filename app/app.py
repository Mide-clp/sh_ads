from flask import Flask, render_template, request, jsonify, flash, redirect, url_for
import pandas as pd
import psycopg2
import os
from datetime import datetime
import json
from dotenv import load_dotenv
from openai import OpenAI

# Load environment variables
load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv('FLASK_SECRET_KEY', 'your-secret-key-here')  

# Database configuration from environment variables
DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'port': os.getenv('DB_PORT', '5432'),
    'database': os.getenv('DB_NAME', 'analytics_db'),
    'user': os.getenv('DB_USER', 'your_username'),
    'password': os.getenv('DB_PASSWORD', 'your_password')
}

# OpenAI configuration
try:
    openai_client = OpenAI(api_key=os.getenv('OPENAI_API_KEY'))
except Exception as e:
    print(f"Warning: Could not initialize OpenAI client: {e}")
    openai_client = None

# Allowed tables - restrict access to only these tables
ALLOWED_TABLES = {
    'fct__client_engagement',
    'ads_performance_30day_comparison'
}

def load_table_documentation():
    """Load table documentation from file"""
    try:
        doc_path = os.path.join(os.path.dirname(__file__), 'table_documentation.txt')
        with open(doc_path, 'r', encoding='utf-8') as file:
            return file.read()
    except Exception as e:
        print(f"Error loading table documentation: {e}")
        return "Error: Could not load table documentation"

def get_db_connection():
    """Create a PostgreSQL database connection"""
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        return conn
    except Exception as e:
        print(f"Database connection error: {e}")
        return None

def generate_sql_query(user_question):
    """Generate SQL query from natural language using OpenAI"""
    try:
        if not os.getenv('OPENAI_API_KEY'):
            return None, "OpenAI API key not configured"
        
        if openai_client is None:
            return None, "OpenAI client not properly initialized"
        
        # Load table documentation from file
        table_documentation = load_table_documentation()
        
        # Create a more structured and consistent prompt
        system_prompt = """You are a SQL expert specializing in advertising analytics. Your task is to generate PostgreSQL queries based on user questions.

IMPORTANT RULES:
1. Generate ONLY SQL queries - no explanations, no markdown formatting
2. Use ONLY the two allowed tables: fct__client_engagement and ads_performance_30day_comparison
3. Use lowercase table and column names exactly as specified
4. Always include LIMIT clause (e.g., LIMIT 1000) for large result sets
5. Use proper PostgreSQL syntax
6. Return clean SQL without ```sql or ``` markers

AVAILABLE TABLES AND COLUMNS:
{table_documentation}
"""

        user_prompt = f"Generate a SQL query for: {user_question}"
        
        response = openai_client.responses.create(
            model="gpt-4o-mini",
            instructions=system_prompt.format(table_documentation=table_documentation),
            input=user_prompt
        )
        
        sql_query = response.output_text.strip()
        
        # Clean up the response - remove any markdown formatting
        if sql_query.startswith('```sql'):
            sql_query = sql_query[6:]
        if sql_query.startswith('```'):
            sql_query = sql_query[3:]
        if sql_query.endswith('```'):
            sql_query = sql_query[:-3]
        
        sql_query = sql_query.strip()
        
        # Basic validation to ensure it looks like SQL
        if not sql_query.upper().startswith('SELECT'):
            return None, "Generated query is not a valid SELECT statement"
        
        return sql_query, None
        
    except Exception as e:
        return None, f"Error generating SQL query: {str(e)}"

def validate_query(query):
    """Validate that the query only accesses allowed tables"""
    query_upper = query.upper()
    print(f"Validating query: {query}")
    
    # Check if the query contains any of the allowed tables (case insensitive)
    has_allowed_table = any(table.upper() in query_upper for table in ALLOWED_TABLES)
    
    # Check for potentially dangerous operations (but allow SELECT)
    dangerous_keywords = ['DROP', 'CREATE', 'ALTER', 'DELETE', 'TRUNCATE', 'GRANT', 'REVOKE', 'INSERT', 'UPDATE']
    for keyword in dangerous_keywords:
        if keyword in query_upper:
            return False, f"Operation '{keyword}' is not allowed for security reasons. Only SELECT queries are permitted."
    
    # If we have allowed tables and no dangerous operations, allow the query
    if has_allowed_table:
        return True, "Query validated"
    
    # Check for common SQL keywords that might indicate table access
    sql_keywords = ['FROM', 'JOIN']
    for keyword in sql_keywords:
        if keyword in query_upper:
            # Provide a more helpful error message
            return False, f"Query references tables that are not accessible. You can only query: {', '.join(ALLOWED_TABLES)}. Please check your table names and try again."
    
    # For queries without table references (like SELECT 1), allow them
    if query_upper.strip().startswith('SELECT'):
        return True, "Query validated"
    
    return False, f"Query validation failed. You can only query the following tables: {', '.join(ALLOWED_TABLES)}"

def execute_query(query, limit=1000):
    """Execute a SQL query and return results"""
    # Validate query first
    is_valid, message = validate_query(query)
    if not is_valid:
        return None, f"Query validation failed: {message}"
    
    conn = get_db_connection()
    if not conn:
        return None, "Database connection failed"
    
    try:
        # Add LIMIT clause if not present to prevent overwhelming results
        if 'LIMIT' not in query.upper():
            # query += f" LIMIT {limit}"
            query = query.lower()
        
        df = pd.read_sql_query(query, conn)
        conn.close()
        return df, None
    except Exception as e:
        conn.close()
        return None, str(e)

@app.route('/')
def index():
    """Main dashboard page"""
    return render_template('index.html')

@app.route('/ai-query', methods=['GET', 'POST'])
def ai_query():
    """AI-powered query page"""
    if request.method == 'POST':
        user_question = request.form.get('user_question', '').strip()
        
        if not user_question:
            flash('Please enter a question', 'error')
            return render_template('ai_query.html')
        
        # Generate SQL query from natural language
        sql_query, error = generate_sql_query(user_question)
        
        if error:
            flash(f'AI Error: {error}', 'error')
            return render_template('ai_query.html', question=user_question)
        
        if not sql_query:
            flash('Could not generate a SQL query for your question', 'error')
            return render_template('ai_query.html', question=user_question)
        
        # Execute the generated query
        results, query_error = execute_query(sql_query)
        
        if query_error:
            flash(f'Query Error: {query_error}', 'error')
            return render_template('ai_query.html', 
                                 question=user_question, 
                                 generated_sql=sql_query)
        
        if results is not None and not results.empty:
            # Convert DataFrame to HTML table
            table_html = results.to_html(classes='table table-striped table-bordered', index=False)
            flash(f'AI generated query executed successfully! Found {len(results)} rows.', 'success')
            return render_template('ai_query.html', 
                                 question=user_question,
                                 generated_sql=sql_query,
                                 results=results, 
                                 table_html=table_html,
                                 row_count=len(results))
        else:
            flash('AI generated query executed but returned no results.', 'info')
            return render_template('ai_query.html', 
                                 question=user_question,
                                 generated_sql=sql_query)
    
    return render_template('ai_query.html')

@app.route('/query', methods=['GET', 'POST'])
def query():
    """Query execution page"""
    if request.method == 'POST':
        sql_query = request.form.get('sql_query', '').strip()
        
        if not sql_query:
            flash('Please enter a SQL query', 'error')
            return render_template('query.html')
        
        # Execute the query
        results, error = execute_query(sql_query)
        
        if error:
            flash(f'Query Error: {error}', 'error')
            return render_template('query.html', query=sql_query)
        
        if results is not None and not results.empty:
            # Convert DataFrame to HTML table
            table_html = results.to_html(classes='table table-striped table-bordered', index=False)
            flash(f'Query executed successfully! Found {len(results)} rows.', 'success')
            return render_template('query.html', 
                                 query=sql_query, 
                                 results=results, 
                                 table_html=table_html,
                                 row_count=len(results))
        else:
            flash('Query executed but returned no results.', 'info')
            return render_template('query.html', query=sql_query)
    
    return render_template('query.html')

@app.route('/tables')
def tables():
    """Show available tables and their schemas"""
    conn = get_db_connection()
    if not conn:
        flash('Database connection failed', 'error')
        return render_template('tables.html', tables=[])
    
    try:
        # Only get allowed tables
        cursor = conn.cursor()
        table_info = []
        
        for table_name in ALLOWED_TABLES:
            # Check if table exists
            cursor.execute("""
                SELECT EXISTS (
                    SELECT FROM information_schema.tables 
                    WHERE table_schema = 'public' 
                    AND table_name = %s
                );
            """, (table_name,))
            
            if cursor.fetchone()[0]:
                # Get table schema - simplified query
                cursor.execute("""
                    SELECT 
                        c.column_name, 
                        c.data_type, 
                        c.is_nullable, 
                        c.column_default,
                        CASE 
                            WHEN tc.constraint_type = 'PRIMARY KEY' THEN 'YES'
                            ELSE 'NO'
                        END as is_primary_key
                    FROM information_schema.columns c
                    LEFT JOIN information_schema.key_column_usage kcu 
                        ON c.table_name = kcu.table_name 
                        AND c.column_name = kcu.column_name
                    LEFT JOIN information_schema.table_constraints tc 
                        ON kcu.constraint_name = tc.constraint_name
                        AND tc.constraint_type = 'PRIMARY KEY'
                    WHERE c.table_name = %s
                    ORDER BY c.ordinal_position;
                """, (table_name,))
                columns = cursor.fetchall()
                
                # Get row count
                cursor.execute(f"SELECT COUNT(*) FROM {table_name};")
                row_count = cursor.fetchone()[0]
                
                table_info.append({
                    'name': table_name,
                    'columns': columns,
                    'row_count': row_count
                })
        
        conn.close()
        return render_template('tables.html', tables=table_info)
    
    except Exception as e:
        conn.close()
        flash(f'Error loading tables: {e}', 'error')
        return render_template('tables.html', tables=[])

@app.route('/dashboard')
def dashboard():
    """Analytics dashboard with predefined queries"""
    conn = get_db_connection()
    if not conn:
        flash('Database connection failed', 'error')
        return render_template('dashboard.html')
    
    try:
        
        queries = {
            'total_spend': 'SELECT SUM(spend) as total_spend FROM fct__client_engagement',
            'total_revenue': 'SELECT SUM(revenue) as total_revenue FROM fct__client_engagement',
            'campaign_performance': """
                SELECT 
                    campaign,
                    SUM(spend) as total_spend,
                    SUM(revenue) as total_revenue,
                    ROUND(SUM(revenue) / SUM(spend) * 100, 2) as roas_percentage
                FROM fct__client_engagement 
                GROUP BY campaign 
                ORDER BY total_revenue DESC
                LIMIT 10
            """,
            'platform_performance': """
                SELECT 
                    platform,
                    SUM(spend) as total_spend,
                    SUM(clicks) as total_clicks,
                    ROUND(AVG(ctr_percentage), 2) as avg_ctr
                FROM fct__client_engagement 
                GROUP BY platform
            """,
            'recent_performance': """
                SELECT 
                    date,
                    SUM(spend) as daily_spend,
                    SUM(revenue) as daily_revenue,
                    ROUND(SUM(revenue) / SUM(spend) * 100, 2) as daily_roas
                FROM fct__client_engagement 
                WHERE date >= CURRENT_DATE - INTERVAL '7 days'
                GROUP BY date
                ORDER BY date DESC
            """,
            'trending_campaigns': """
                SELECT 
                    campaign,
                    daily_spend,
                    daily_revenue,
                    daily_roas_percentage,
                    ctr_trend,
                    spend_pct_change
                FROM ads_performance_30day_comparison 
                WHERE ctr_trend = '🟢'
                ORDER BY daily_spend DESC
                LIMIT 5
            """,
            'growth_analysis': """
                SELECT 
                    campaign,
                    platform,
                    spend_pct_change,
                    revenue_pct_change,
                    ctr_trend,
                    conversion_trend
                FROM ads_performance_30day_comparison 
                WHERE spend_pct_change > 0
                ORDER BY spend_pct_change DESC
                LIMIT 10
            """
        }
        
        results = {}
        for key, query in queries.items():
            try:
                df = pd.read_sql_query(query, conn)
                results[key] = df
            except Exception as e:
                results[key] = pd.DataFrame()  # Empty DataFrame on error
        
        conn.close()
        return render_template('dashboard.html', results=results)
    
    except Exception as e:
        conn.close()
        flash(f'Error loading dashboard: {e}', 'error')
        return render_template('dashboard.html')

@app.route('/api/execute', methods=['POST'])
def api_execute():
    """API endpoint for executing queries via AJAX"""
    data = request.get_json()
    sql_query = data.get('query', '').strip()
    
    if not sql_query:
        return jsonify({'error': 'No query provided'}), 400
    
    # Validate query first
    is_valid, message = validate_query(sql_query)
    if not is_valid:
        return jsonify({'error': f'Query validation failed: {message}'}), 400
    
    results, error = execute_query(sql_query)
    
    if error:
        return jsonify({'error': error}), 400
    
    if results is not None and not results.empty:
        # Convert DataFrame to JSON
        return jsonify({
            'success': True,
            'data': results.to_dict('records'),
            'columns': results.columns.tolist(),
            'row_count': len(results)
        })
    else:
        return jsonify({
            'success': True,
            'data': [],
            'columns': [],
            'row_count': 0
        })

if __name__ == '__main__':
    # Check database connection on startup
    test_conn = get_db_connection()
    if test_conn:
        print("✅ Database connection successful!")
        test_conn.close()
    else:
        print("❌ Database connection failed!")
        print("Please check your environment variables and database configuration.")
    
    # Check OpenAI client status
    if openai_client is not None:
        print("✅ OpenAI client initialized successfully!")
    else:
        print("⚠️  OpenAI client not available - AI features will be disabled!")
        print("Please check your OpenAI API key and dependencies.")
    
    print(f"🔒 Access restricted to tables: {', '.join(ALLOWED_TABLES)}")
    
    # Get configuration from environment variables
    host = os.getenv('APP_HOST', '0.0.0.0')
    port = int(os.getenv('APP_PORT', 5000))
    debug = os.getenv('FLASK_DEBUG', 'True').lower() == 'true'
    
    app.run(debug=debug, host=host, port=port)
