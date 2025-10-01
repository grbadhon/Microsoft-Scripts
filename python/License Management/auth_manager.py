"""
Authentication manager for Microsoft Graph API
"""
from azure.identity import ClientSecretCredential
import os
from config import CLIENT_ID, TENANT_ID, SCOPES
import logging

# Configure logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s: %(message)s')
logger = logging.getLogger(__name__)

class AuthManager:
    """Handles authentication with Microsoft Graph API"""
    _instance = None
    _credential = None

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super(AuthManager, cls).__new__(cls)
        return cls._instance

    def __init__(self):
        if not hasattr(self, 'initialized'):
            self.initialized = True

    def authenticate(self):
        """Authenticate using client credentials"""
        if not CLIENT_ID:
            logger.error("CLIENT_ID not found in environment variables")
            raise ValueError("AZURE_CLIENT_ID not found in environment variables")
        if not TENANT_ID:
            logger.error("TENANT_ID not found in environment variables")
            raise ValueError("AZURE_TENANT_ID not found in environment variables")
        if not SCOPES:
            logger.error("SCOPES not found in environment variables")
            raise ValueError("GRAPH_SCOPES not found in environment variables")

        try:
            client_secret = os.getenv('AZURE_CLIENT_SECRET')
            logger.info(f"Has client secret: {bool(client_secret)}")
            
            # Use client credentials flow
            self._credential = ClientSecretCredential(
                tenant_id=TENANT_ID,
                client_id=CLIENT_ID,
                client_secret=client_secret
            )
            return self._credential
        except Exception as e:
            self._credential = None
            logger.error(f"Authentication error: {str(e)}")
            raise ValueError(f"Failed to initialize authentication: {str(e)}")

    def get_credential(self):
        """Get the current credential"""
        if not self._credential:
            self.authenticate()
        return self._credential
