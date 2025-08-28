#!/usr/bin/env python3
"""
WSGI entry point for the Analytics Dashboard Flask application.
This file is used by Gunicorn to serve the application in production.
"""

import os
import sys

# Add the app directory to the Python path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# Load environment variables
from dotenv import load_dotenv
load_dotenv()

# Import the Flask app
from app import app

if __name__ == "__main__":
    # For development server
    app.run(debug=False, host='0.0.0.0', port=8000)
