"""
Configuration settings for the License Management POC
"""
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Azure AD Configuration
CLIENT_ID = os.getenv('AZURE_CLIENT_ID')
TENANT_ID = os.getenv('AZURE_TENANT_ID')
SCOPES = [os.getenv('GRAPH_SCOPES', 'https://graph.microsoft.com/.default')]

# Graph API Endpoints
GRAPH_BASE_URL = "https://graph.microsoft.com/v1.0"
LICENSE_ENDPOINT = f"{GRAPH_BASE_URL}/subscribedSkus"
USERS_ENDPOINT = f"{GRAPH_BASE_URL}/users"
USAGE_REPORTS_ENDPOINT = f"{GRAPH_BASE_URL}/reports"

# License Types (automatically populated from tenant)
LICENSE_TYPES = {
    'SPE_E3': 'E3',
    'SPE_E5': 'E5',
    'SPE_F3': 'F3',
    'O365_BUSINESS_PREMIUM': 'Business Premium',
    'ENTERPRISEPACK': 'E3',
    'ENTERPRISEPREMIUM': 'E5',
    'DESKLESSPACK': 'F3',
    'SPB': 'Business Premium'
}

# Analysis Settings
USAGE_THRESHOLD = 30  # Days of inactivity to flag
COST_THRESHOLD = 0.8  # Usage threshold for cost optimization
BATCH_SIZE = 100      # Number of users to process in batch
