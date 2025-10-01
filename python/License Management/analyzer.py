"""
License usage analysis and optimization module
"""
import pandas as pd
import numpy as np
from datetime import datetime, timedelta
from config import USAGE_THRESHOLD, COST_THRESHOLD, LICENSE_TYPES

class LicenseAnalyzer:
    def __init__(self, graph_client):
        self.graph_client = graph_client
        self.licenses_df = None
        self.users_df = None
        
    def load_data(self):
        """Load license and user data"""
        self.licenses_df = self.graph_client.get_licenses()
        self.users_df = self.graph_client.get_users_with_licenses()
        
    def analyze_usage(self):
        """Analyze license usage patterns"""
        if self.users_df is None:
            self.load_data()
            
        usage_data = []
        for _, user in self.users_df.iterrows():
            activity = self.graph_client.get_user_activity(user['id'])
            if activity is not None:
                last_activity = activity['activityDate'].max()
                days_inactive = (datetime.now() - last_activity).days
                
                usage_data.append({
                    'user_id': user['id'],
                    'display_name': user['displayName'],
                    'days_inactive': days_inactive,
                    'licenses': user['assignedLicenses']
                })
                
        return pd.DataFrame(usage_data)
    
    def identify_optimization_opportunities(self):
        """Identify potential license optimization opportunities"""
        usage_data = self.analyze_usage()
        
        opportunities = {
            'inactive_users': [],
            'license_downgrades': [],
            'cost_savings': 0.0
        }
        
        # Find inactive users
        inactive_users = usage_data[usage_data['days_inactive'] > USAGE_THRESHOLD]
        opportunities['inactive_users'] = inactive_users.to_dict('records')
        
        # Calculate potential cost savings
        for user in inactive_users.to_dict('records'):
            for license in user['licenses']:
                license_info = self.licenses_df[
                    self.licenses_df['skuId'] == license['skuId']
                ].iloc[0]
                opportunities['cost_savings'] += license_info['price']
                
        return opportunities
    
    def generate_recommendations(self):
        """Generate license optimization recommendations"""
        opportunities = self.identify_optimization_opportunities()
        
        recommendations = []
        
        # Recommendations for inactive users
        for user in opportunities['inactive_users']:
            recommendations.append({
                'type': 'remove_license',
                'user': user['display_name'],
                'reason': f"User inactive for {user['days_inactive']} days",
                'potential_savings': sum([
                    self.licenses_df[
                        self.licenses_df['skuId'] == license['skuId']
                    ].iloc[0]['price']
                    for license in user['licenses']
                ])
            })
            
        return {
            'recommendations': recommendations,
            'total_potential_savings': opportunities['cost_savings'],
            'affected_users': len(opportunities['inactive_users'])
        }
