"""
Microsoft Graph API client for License Management
"""
from auth_manager import AuthManager
from config import LICENSE_ENDPOINT, USERS_ENDPOINT
import pandas as pd
import logging
from msgraph import GraphServiceClient
from azure.identity import ClientSecretCredential
from kiota_authentication_azure.azure_identity_authentication_provider import AzureIdentityAuthenticationProvider

# Configure logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s: %(message)s')
logger = logging.getLogger(__name__)

class GraphAPIClient:
    """Client for interacting with Microsoft Graph API"""
    def __init__(self):
        self.auth_manager = AuthManager()
        self.credential = self.auth_manager.authenticate()
        # Create authentication provider
        auth_provider = AzureIdentityAuthenticationProvider(self.credential)
        # Create Graph client using GraphServiceClient
        self.client = GraphServiceClient(auth_provider)

    def get_licenses(self):
        """Get all licenses from the tenant"""
        try:
            # Use the Graph client to fetch subscribed SKUs
            result = self.client.organization.subscribed_skus.get()
            
            if not result:
                logger.error("Failed to retrieve licenses: No response")
                return None
            
            # Convert to list for DataFrame
            licenses = [sku.to_dict() for sku in result.value]
            return pd.DataFrame(licenses)
        except Exception as e:
            logger.error(f"Error getting licenses: {e}")
            return None

    def get_users_with_licenses(self, query_params=None):
        """Get all users with their license assignments"""
        try:
            # Prepare select parameter
            select = ["id", "displayName", "userPrincipalName", "assignedLicenses"]
            
            # Use the Graph client to fetch users
            result = self.client.users.get(
                select=select,
                top=999  # Maximum number of users to retrieve
            )
            
            if not result:
                logger.error("Failed to retrieve users: No response")
                return None
            
            # Convert to list for DataFrame
            users = [user.to_dict() for user in result.value]
            return pd.DataFrame(users)
        except Exception as e:
            logger.error(f"Error getting users: {e}")
            return None

    def get_user_activity(self, user_id):
        """Get user's activity for the last 30 days"""
        try:
            # Fetch user activities
            result = self.client.users.by_user_id(user_id).activities.get()
            
            if not result:
                logger.error("Failed to retrieve user activities: No response")
                return None
            
            # Convert to list for DataFrame
            activities = [activity.to_dict() for activity in result.value]
            return pd.DataFrame(activities)
        except Exception as e:
            logger.error(f"Error getting user activity: {e}")
            return None

    def get_service_usage(self, user_id):
        """Get service usage for a specific user"""
        try:
            # Fetch user service usage
            result = self.client.users.by_user_id(user_id).usage_rights.get()
            
            if not result:
                logger.error("Failed to retrieve service usage: No response")
                return None
            
            # Convert to list for DataFrame
            usage = [right.to_dict() for right in result.value]
            return pd.DataFrame(usage)
        except Exception as e:
            logger.error(f"Error getting service usage: {e}")
            return None
