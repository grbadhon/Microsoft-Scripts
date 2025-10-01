"""
Advanced Machine Learning Engine for M365 License Optimization
Features:
- Department-based usage analysis
- App-specific utilization tracking
- Cost prediction and optimization
- Security risk assessment
- Automated license rightsizing
"""
import pandas as pd
import numpy as np
from sklearn.cluster import KMeans
from sklearn.preprocessing import StandardScaler
from sklearn.ensemble import RandomForestClassifier, IsolationForest
from sklearn.linear_model import LinearRegression
from datetime import datetime, timedelta

class LicenseMLEngine:
    def __init__(self):
        self.scaler = StandardScaler()
        self.usage_classifier = RandomForestClassifier(n_estimators=100)
        self.anomaly_detector = IsolationForest(contamination=0.1)
        self.usage_predictor = LinearRegression()
        self.growth_predictor = LinearRegression()  # For predicting usage growth
        self.feature_predictor = RandomForestClassifier(n_estimators=100)  # For predicting feature needs
        
    def analyze_app_usage(self, usage_data):
        """
        Analyze detailed app usage patterns per user
        """
        app_metrics = {
            'outlook': {
                'min_hours': 1,
                'weight': 0.2,
                'e3_threshold': 20,
                'e5_threshold': 30
            },
            'teams': {
                'min_hours': 2,
                'weight': 0.25,
                'e3_threshold': 25,
                'e5_threshold': 40
            },
            'sharepoint': {
                'min_hours': 1,
                'weight': 0.15,
                'e3_threshold': 15,
                'e5_threshold': 25
            },
            'onedrive': {
                'min_hours': 1,
                'weight': 0.1,
                'e3_threshold': 10,
                'e5_threshold': 20
            },
            'power_bi': {
                'min_hours': 0.5,
                'weight': 0.15,
                'e3_threshold': 5,
                'e5_threshold': 15
            },
            'power_apps': {
                'min_hours': 0.5,
                'weight': 0.15,
                'e3_threshold': 2,
                'e5_threshold': 10
            }
        }
        
        results = []
        for user in usage_data:
            score = 0
            app_usage = {}
            for app, metrics in app_metrics.items():
                hours = user[f'{app}_hours']
                app_usage[app] = {
                    'hours': hours,
                    'meets_minimum': hours >= metrics['min_hours'],
                    'utilization': min(hours / metrics['e5_threshold'] * 100, 100)
                }
                score += (hours / metrics['e5_threshold']) * metrics['weight']
            
            results.append({
                'user_id': user['id'],
                'score': min(score * 100, 100),
                'app_usage': app_usage
            })
            
        return pd.DataFrame(results)

    def analyze_department_patterns(self, usage_data, dept_data):
        """
        Analyze license usage patterns by department
        """
        dept_analysis = {}
        
        for dept in dept_data['department'].unique():
            dept_users = usage_data[usage_data['department'] == dept]
            
            dept_analysis[dept] = {
                'total_users': len(dept_users),
                'license_distribution': dept_users['license_type'].value_counts().to_dict(),
                'avg_usage_score': dept_users['usage_score'].mean(),
                'potential_savings': self._calculate_dept_savings(dept_users),
                'recommended_actions': self._get_dept_recommendations(dept_users)
            }
            
        return dept_analysis

    def predict_license_needs(self, historical_data, dept_data, growth_data):
        """
        Predict future license needs considering department growth and usage patterns
        """
        predictions = {}
        
        for dept in dept_data['department'].unique():
            dept_history = historical_data[historical_data['department'] == dept]
            dept_growth = growth_data.get(dept, 1.0)  # Default to no growth
            
            # Current usage
            current = {
                'E3': dept_history['E3_count'].iloc[-1],
                'E5': dept_history['E5_count'].iloc[-1],
                'F3': dept_history['F3_count'].iloc[-1]
            }
            
            # Predict next quarter
            predictions[dept] = {
                'current': current,
                'next_quarter': {
                    'E3': int(current['E3'] * dept_growth),
                    'E5': int(current['E5'] * dept_growth),
                    'F3': int(current['F3'] * dept_growth)
                },
                'confidence_score': self._calculate_prediction_confidence(dept_history)
            }
            
        return predictions

    def generate_optimization_plan(self, usage_analysis, dept_analysis, cost_data):
        """
        Generate comprehensive license optimization plan
        """
        plan = {
            'immediate_actions': [],
            'short_term_actions': [],
            'long_term_actions': [],
            'cost_impact': {
                'monthly_savings': 0,
                'annual_savings': 0,
                'implementation_cost': 0
            },
            'risk_assessment': []
        }
        
        # Immediate actions (next 30 days)
        inactive_users = self._identify_inactive_users(usage_analysis)
        underutilized_licenses = self._identify_underutilized_licenses(usage_analysis)
        
        for user in inactive_users:
            plan['immediate_actions'].append({
                'action': 'remove_license',
                'user_id': user['id'],
                'savings': user['license_cost'],
                'risk_level': 'low',
                'justification': f"No activity for {user['inactive_days']} days"
            })
            
        # Short-term actions (1-3 months)
        for dept, analysis in dept_analysis.items():
            if analysis['avg_usage_score'] < 0.6:  # Less than 60% utilization
                plan['short_term_actions'].append({
                    'action': 'department_audit',
                    'department': dept,
                    'potential_savings': analysis['potential_savings'],
                    'affected_users': analysis['total_users']
                })
                
        # Long-term actions (3-6 months)
        future_needs = self.predict_license_needs(usage_analysis, dept_analysis, {})
        for dept, prediction in future_needs.items():
            if prediction['trend'] == 'decreasing':
                plan['long_term_actions'].append({
                    'action': 'gradual_reduction',
                    'department': dept,
                    'reduction_amount': prediction['recommended_reduction'],
                    'timeline': 'next_6_months'
                })
                
        # Calculate total impact
        plan['cost_impact'] = self._calculate_total_impact(plan)
        plan['risk_assessment'] = self._assess_implementation_risks(plan)
        
        return plan

    def predict_future_requirements(self, historical_data, prediction_months=3):
        """
        Predict future license requirements based on historical usage patterns
        Args:
            historical_data: DataFrame containing historical usage data
            prediction_months: Number of months to predict into the future
        Returns:
            Dictionary containing predicted requirements and confidence scores
        """
        try:
            # Prepare time series data
            historical_data['timestamp'] = pd.to_datetime(historical_data['timestamp'])
            historical_data = historical_data.sort_values('timestamp')
            
            # Extract trends for key metrics
            usage_trends = {}
            for feature in ['teams', 'outlook', 'sharepoint', 'security_features', 'compliance_features']:
                if feature in historical_data.columns:
                    X = (historical_data['timestamp'] - historical_data['timestamp'].min()).dt.days.values.reshape(-1, 1)
                    y = historical_data[feature].values
                    self.growth_predictor.fit(X, y)
                    
                    # Predict future values
                    future_days = np.array(range(X[-1][0], X[-1][0] + (prediction_months * 30))).reshape(-1, 1)
                    predicted_values = self.growth_predictor.predict(future_days)
                    usage_trends[feature] = {
                        'current': y[-1],
                        'predicted': predicted_values[-1],
                        'growth_rate': (predicted_values[-1] - y[-1]) / y[-1] * 100
                    }
            
            # Analyze feature adoption patterns
            feature_adoption = self.predict_feature_adoption(historical_data)
            
            # Generate upgrade recommendations
            recommendations = self.generate_upgrade_recommendations(usage_trends, feature_adoption)
            
            return {
                'usage_trends': usage_trends,
                'feature_adoption': feature_adoption,
                'recommendations': recommendations,
                'confidence_score': self.calculate_prediction_confidence(usage_trends)
            }
        except Exception as e:
            print(f"Error in predicting future requirements: {str(e)}")
            return None

    def predict_feature_adoption(self, historical_data):
        """
        Predict which features a user or department is likely to adopt in the future
        """
        try:
            # Analyze feature usage patterns
            feature_patterns = {}
            advanced_features = [
                'advanced_security',
                'compliance_center',
                'power_bi',
                'advanced_analytics',
                'audio_conferencing'
            ]
            
            for feature in advanced_features:
                if feature in historical_data.columns:
                    recent_data = historical_data.sort_values('timestamp').tail(90)  # Last 90 days
                    usage_frequency = recent_data[feature].mean()
                    usage_trend = recent_data[feature].diff().mean()
                    
                    feature_patterns[feature] = {
                        'current_usage': usage_frequency,
                        'trend': usage_trend,
                        'adoption_likelihood': self.calculate_adoption_likelihood(usage_frequency, usage_trend)
                    }
            
            return feature_patterns
        except Exception as e:
            print(f"Error in predicting feature adoption: {str(e)}")
            return {}

    def generate_upgrade_recommendations(self, usage_trends, feature_adoption):
        """
        Generate specific upgrade recommendations based on predicted usage and feature adoption
        """
        recommendations = []
        
        # Check for high usage growth
        high_growth_features = [f for f, data in usage_trends.items() 
                              if data['growth_rate'] > 20]  # 20% growth threshold
        
        # Check for advanced feature adoption
        likely_adoptions = [f for f, data in feature_adoption.items() 
                          if data['adoption_likelihood'] > 0.7]  # 70% likelihood threshold
        
        # Generate recommendations
        if len(high_growth_features) >= 2 or len(likely_adoptions) >= 2:
            recommendations.append({
                'type': 'upgrade',
                'from_license': 'E3',
                'to_license': 'E5',
                'reason': 'High growth in feature usage and likely adoption of advanced features',
                'priority': 'High',
                'potential_benefits': self.calculate_upgrade_benefits(usage_trends, feature_adoption)
            })
        
        return recommendations

    def calculate_adoption_likelihood(self, usage_frequency, usage_trend):
        """
        Calculate the likelihood of feature adoption based on usage patterns
        """
        # Normalize values between 0 and 1
        freq_score = min(1.0, usage_frequency)
        trend_score = max(0.0, min(1.0, (usage_trend + 1) / 2))
        
        # Weight the scores (giving more weight to trend)
        return 0.4 * freq_score + 0.6 * trend_score

    def calculate_prediction_confidence(self, usage_trends):
        """
        Calculate confidence score for predictions
        """
        confidence_scores = []
        for feature, data in usage_trends.items():
            # Calculate variance in predictions
            if abs(data['growth_rate']) > 100:  # Unrealistic growth
                confidence_scores.append(0.5)
            else:
                confidence_scores.append(0.8)
        
        return sum(confidence_scores) / len(confidence_scores) if confidence_scores else 0.0

    def calculate_upgrade_benefits(self, usage_trends, feature_adoption):
        """
        Calculate potential benefits of license upgrade
        """
        benefits = {
            'productivity_gain': 0.0,
            'cost_efficiency': 0.0,
            'security_improvements': 0.0
        }
        
        # Calculate based on feature adoption and usage trends
        if feature_adoption:
            security_features = ['advanced_security', 'compliance_center']
            productivity_features = ['power_bi', 'advanced_analytics']
            
            for feature, data in feature_adoption.items():
                if feature in security_features and data['adoption_likelihood'] > 0.7:
                    benefits['security_improvements'] += 0.3
                if feature in productivity_features and data['adoption_likelihood'] > 0.7:
                    benefits['productivity_gain'] += 0.25
        
        # Adjust based on usage trends
        for feature, data in usage_trends.items():
            if data['growth_rate'] > 20:
                benefits['cost_efficiency'] += 0.2
        
        return {k: min(1.0, v) for k, v in benefits.items()}

    def _calculate_dept_savings(self, dept_users):
        """Calculate potential savings for a department"""
        savings = 0
        for _, user in dept_users.iterrows():
            if user['usage_score'] < 0.3:  # Very low usage
                savings += self._get_license_cost(user['license_type'])
            elif user['usage_score'] < 0.6:  # Moderate usage
                savings += self._get_downgrade_savings(user['license_type'])
        return savings

    def _get_dept_recommendations(self, dept_users):
        """Generate department-specific recommendations"""
        recommendations = []
        usage_patterns = dept_users['usage_score'].describe()
        
        if usage_patterns['mean'] < 0.5:
            recommendations.append({
                'action': 'department_audit',
                'priority': 'high',
                'reason': 'Low average usage across department'
            })
            
        if usage_patterns['std'] > 0.3:
            recommendations.append({
                'action': 'license_redistribution',
                'priority': 'medium',
                'reason': 'High variance in usage patterns'
            })
            
        return recommendations

    def _calculate_prediction_confidence(self, historical_data):
        """Calculate confidence score for predictions"""
        if len(historical_data) < 3:
            return 0.5
        
        # Check data consistency and patterns
        variance = historical_data['total_licenses'].var()
        trend_consistency = self._calculate_trend_consistency(historical_data)
        
        confidence = 0.8 - (variance * 0.1) + (trend_consistency * 0.2)
        return max(min(confidence, 1.0), 0.0)

    def _calculate_trend_consistency(self, data):
        """Calculate how consistent the usage trend is"""
        changes = data['total_licenses'].pct_change()
        return 1 - abs(changes.std())

    def _get_license_cost(self, license_type):
        """Get cost for a license type"""
        costs = {'E5': 35, 'E3': 20, 'F3': 10}
        return costs.get(license_type, 0)

    def _get_downgrade_savings(self, current_license):
        """Calculate savings from license downgrade"""
        if current_license == 'E5':
            return 15  # E5 to E3
        elif current_license == 'E3':
            return 10  # E3 to F3
        return 0

    def _calculate_total_impact(self, plan):
        """Calculate total financial impact of the optimization plan"""
        monthly_savings = sum(action['savings'] for action in plan['immediate_actions'])
        monthly_savings += sum(action['potential_savings'] * 0.8 for action in plan['short_term_actions'])
        monthly_savings += sum(action.get('reduction_amount', 0) * 0.6 for action in plan['long_term_actions'])
        
        return {
            'monthly_savings': monthly_savings,
            'annual_savings': monthly_savings * 12,
            'implementation_cost': len(plan['immediate_actions']) * 2 * 50  # Assuming $50/hour implementation cost
        }

    def _assess_implementation_risks(self, plan):
        """Assess risks associated with the optimization plan"""
        risks = []
        
        if len(plan['immediate_actions']) > 50:
            risks.append({
                'type': 'operational',
                'level': 'high',
                'description': 'Large number of immediate changes may impact operations',
                'mitigation': 'Implement changes in phases over 4 weeks'
            })
            
        dept_changes = {}
        for action in plan['short_term_actions']:
            dept = action['department']
            dept_changes[dept] = dept_changes.get(dept, 0) + 1
            
        for dept, count in dept_changes.items():
            if count > 3:
                risks.append({
                    'type': 'organizational',
                    'level': 'medium',
                    'description': f'Multiple changes in {dept} department',
                    'mitigation': 'Coordinate with department head for change management'
                })
                
        return risks
