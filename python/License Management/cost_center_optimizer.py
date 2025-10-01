"""
AI-Powered Cost Center Optimization for License Management
Handles cost allocation, budget predictions, and financial analytics
"""

import pandas as pd
import numpy as np
from sklearn.linear_model import LinearRegression
from datetime import datetime, timedelta

class CostCenterOptimizer:
    def __init__(self):
        self.cost_predictor = LinearRegression()
        self.license_costs = {
            'E5': 38.0,  # Monthly cost per license
            'E3': 32.0,
            'F3': 10.0
        }

    def analyze_department_costs(self, usage_data, department_data):
        """
        Analyze and predict costs per department
        """
        try:
            dept_analysis = {}
            for dept, dept_users in usage_data.groupby('department'):
                current_costs = self._calculate_current_costs(dept_users)
                predicted_costs = self._predict_future_costs(dept_users)
                optimization_opportunities = self._identify_cost_savings(dept_users)
                
                dept_analysis[dept] = {
                    'current_monthly_cost': current_costs,
                    'predicted_costs_next_quarter': predicted_costs,
                    'potential_savings': optimization_opportunities['savings'],
                    'optimization_suggestions': optimization_opportunities['suggestions'],
                    'cost_trends': self._analyze_cost_trends(dept_users),
                    'budget_impact': self._calculate_budget_impact(dept_users, department_data.get(dept, {}))
                }
            
            return dept_analysis
        except Exception as e:
            print(f"Error in department cost analysis: {str(e)}")
            return {}

    def generate_cost_forecast(self, historical_data, forecast_months=12):
        """
        Generate detailed cost forecasts based on historical trends
        """
        forecasts = {
            'monthly_costs': [],
            'cumulative_costs': [],
            'confidence_intervals': []
        }
        
        try:
            # Prepare time series data
            dates = pd.date_range(
                start=datetime.now(),
                periods=forecast_months,
                freq='M'
            )
            
            # Generate baseline forecast
            baseline = self._calculate_baseline_forecast(historical_data)
            growth_factor = self._calculate_growth_factor(historical_data)
            
            for i, date in enumerate(dates):
                monthly_cost = baseline * (1 + growth_factor) ** i
                confidence = self._calculate_forecast_confidence(i)
                
                forecasts['monthly_costs'].append({
                    'date': date,
                    'cost': monthly_cost,
                    'confidence': confidence
                })
                
                # Calculate cumulative costs
                cumulative = sum(f['cost'] for f in forecasts['monthly_costs'])
                forecasts['cumulative_costs'].append({
                    'date': date,
                    'total_cost': cumulative
                })
        
        except Exception as e:
            print(f"Error in cost forecasting: {str(e)}")
        
        return forecasts

    def optimize_budget_allocation(self, department_costs, total_budget):
        """
        Optimize budget allocation across departments based on usage patterns
        """
        try:
            allocations = {}
            total_cost = sum(dept['current_monthly_cost'] for dept in department_costs.values())
            
            for dept, metrics in department_costs.items():
                usage_efficiency = self._calculate_usage_efficiency(metrics)
                growth_factor = self._calculate_dept_growth(metrics)
                
                # Calculate weighted allocation
                base_allocation = (metrics['current_monthly_cost'] / total_cost) * total_budget
                adjusted_allocation = base_allocation * (1 + growth_factor) * usage_efficiency
                
                allocations[dept] = {
                    'recommended_budget': adjusted_allocation,
                    'current_utilization': metrics['current_monthly_cost'] / base_allocation,
                    'growth_factor': growth_factor,
                    'efficiency_score': usage_efficiency,
                    'savings_opportunities': self._identify_savings_opportunities(metrics)
                }
            
            return allocations
        except Exception as e:
            print(f"Error in budget allocation: {str(e)}")
            return {}

    def _calculate_current_costs(self, dept_users):
        """Calculate current monthly costs for department"""
        total_cost = 0
        for _, user in dept_users.iterrows():
            license_type = user.get('license_type', 'E3')  # Default to E3 if not specified
            total_cost += self.license_costs.get(license_type, 0)
        return total_cost

    def _predict_future_costs(self, dept_users, months=3):
        """Predict future costs based on usage trends"""
        current_cost = self._calculate_current_costs(dept_users)
        growth_rate = self._calculate_growth_rate(dept_users)
        return current_cost * (1 + growth_rate) ** months

    def _calculate_growth_rate(self, dept_users):
        """Calculate monthly growth rate based on historical data"""
        try:
            if 'usage_history' in dept_users.columns:
                recent_usage = dept_users['usage_history'].mean()
                past_usage = dept_users['usage_history'].shift(1).mean()
                return (recent_usage - past_usage) / past_usage if past_usage else 0
            return 0.02  # Default growth rate if no historical data
        except Exception:
            return 0.02

    def _identify_cost_savings(self, dept_users):
        """Identify potential cost savings opportunities"""
        savings = 0
        suggestions = []
        
        for _, user in dept_users.iterrows():
            current_license = user.get('license_type', 'E3')
            usage_level = user.get('usage_level', 0.5)
            
            if current_license == 'E5' and usage_level < 0.3:
                savings += (self.license_costs['E5'] - self.license_costs['E3'])
                suggestions.append({
                    'user_id': user.get('user_id'),
                    'action': 'Downgrade to E3',
                    'monthly_savings': self.license_costs['E5'] - self.license_costs['E3']
                })
            elif current_license == 'E3' and usage_level < 0.2:
                savings += (self.license_costs['E3'] - self.license_costs['F3'])
                suggestions.append({
                    'user_id': user.get('user_id'),
                    'action': 'Downgrade to F3',
                    'monthly_savings': self.license_costs['E3'] - self.license_costs['F3']
                })
        
        return {'savings': savings, 'suggestions': suggestions}

    def _analyze_cost_trends(self, dept_users):
        """Analyze historical cost trends"""
        try:
            monthly_costs = []
            if 'usage_history' in dept_users.columns:
                for month in range(12):  # Last 12 months
                    month_usage = dept_users[f'month_{month}_usage'].mean()
                    month_cost = self._calculate_cost_for_usage(month_usage)
                    monthly_costs.append({
                        'month': month,
                        'cost': month_cost,
                        'trend': 'increasing' if month > 0 and month_cost > monthly_costs[-1]['cost'] else 'decreasing'
                    })
            return monthly_costs
        except Exception:
            return []

    def _calculate_cost_for_usage(self, usage):
        """Calculate cost based on usage level"""
        if usage > 0.7:
            return self.license_costs['E5']
        elif usage > 0.3:
            return self.license_costs['E3']
        return self.license_costs['F3']

    def _calculate_budget_impact(self, dept_users, dept_info):
        """Calculate impact on department budget"""
        try:
            current_cost = self._calculate_current_costs(dept_users)
            dept_budget = dept_info.get('monthly_budget', current_cost * 1.2)  # Assume 20% buffer if no budget specified
            
            return {
                'current_cost': current_cost,
                'budget_allocation': dept_budget,
                'utilization_percentage': (current_cost / dept_budget) * 100 if dept_budget else 0,
                'status': 'over_budget' if current_cost > dept_budget else 'under_budget',
                'variance': dept_budget - current_cost
            }
        except Exception as e:
            print(f"Error in budget impact calculation: {str(e)}")
            return {}

    def _calculate_baseline_forecast(self, historical_data):
        """Calculate baseline for cost forecasting"""
        try:
            recent_months = historical_data.tail(3)  # Last 3 months
            return recent_months['total_cost'].mean()
        except Exception:
            return 0

    def _calculate_growth_factor(self, historical_data):
        """Calculate monthly growth factor for forecasting"""
        try:
            if len(historical_data) >= 6:
                recent_average = historical_data.tail(3)['total_cost'].mean()
                past_average = historical_data.iloc[-6:-3]['total_cost'].mean()
                return (recent_average - past_average) / past_average / 3  # Monthly rate
            return 0.02  # Default monthly growth rate
        except Exception:
            return 0.02

    def _calculate_forecast_confidence(self, months_ahead):
        """Calculate confidence score for forecast"""
        # Confidence decreases as we predict further into the future
        return max(0.4, 1 - (months_ahead * 0.05))

    def _calculate_usage_efficiency(self, dept_metrics):
        """Calculate department's license usage efficiency"""
        try:
            if 'optimization_suggestions' in dept_metrics:
                potential_savings = dept_metrics['potential_savings']
                current_cost = dept_metrics['current_monthly_cost']
                return 1 - (potential_savings / current_cost) if current_cost else 1
            return 0.8  # Default efficiency score
        except Exception:
            return 0.8

    def _calculate_dept_growth(self, dept_metrics):
        """Calculate department's growth factor"""
        try:
            if 'cost_trends' in dept_metrics and dept_metrics['cost_trends']:
                recent_costs = [month['cost'] for month in dept_metrics['cost_trends'][-3:]]
                if len(recent_costs) >= 2:
                    return (recent_costs[-1] - recent_costs[0]) / recent_costs[0]
            return 0.05  # Default growth factor
        except Exception:
            return 0.05

    def _identify_savings_opportunities(self, dept_metrics):
        """Identify specific savings opportunities"""
        opportunities = []
        
        if 'optimization_suggestions' in dept_metrics:
            for suggestion in dept_metrics['optimization_suggestions']:
                if suggestion['monthly_savings'] > 50:  # Significant savings threshold
                    opportunities.append({
                        'type': suggestion['action'],
                        'potential_savings': suggestion['monthly_savings'],
                        'priority': 'High' if suggestion['monthly_savings'] > 100 else 'Medium'
                    })
        
        return opportunities
