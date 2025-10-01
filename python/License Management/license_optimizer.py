"""
Advanced License Optimization Engine - Analyzes both feature usage and capability requirements
"""
import pandas as pd
from datetime import datetime, timedelta

class LicenseOptimizer:
    def __init__(self):
        # Detailed feature mapping for each license
        self.license_capabilities = {
            'E5': {
                'email': {
                    'mailbox_size': '100 GB',
                    'archive': True,
                    'retention': True,
                    'dlp': True,
                    'encryption': True
                },
                'teams': {
                    'meetings': True,
                    'webinars': True,
                    'phone': True,
                    'audio_conferencing': True,
                    'recording': True,
                    'live_events': True
                },
                'security': {
                    'defender_o365_p2': True,
                    'azure_ad_p2': True,
                    'conditional_access': True,
                    'pim': True,
                    'insider_risk': True
                },
                'compliance': {
                    'ediscovery': 'Advanced',
                    'data_governance': True,
                    'records_management': True,
                    'communication_compliance': True
                },
                'analytics': {
                    'power_bi_pro': True,
                    'myanalytics': 'Advanced',
                    'power_apps': 'Per user'
                }
            },
            'E3': {
                'email': {
                    'mailbox_size': '100 GB',
                    'archive': True,
                    'retention': 'Basic',
                    'dlp': 'Basic',
                    'encryption': 'Basic'
                },
                'teams': {
                    'meetings': True,
                    'webinars': False,
                    'phone': False,
                    'audio_conferencing': False,
                    'recording': True,
                    'live_events': 'Basic'
                },
                'security': {
                    'defender_o365_p1': True,
                    'azure_ad_p1': True,
                    'conditional_access': True,
                    'pim': False,
                    'insider_risk': False
                },
                'compliance': {
                    'ediscovery': 'Basic',
                    'data_governance': 'Basic',
                    'records_management': False,
                    'communication_compliance': False
                },
                'analytics': {
                    'power_bi_pro': False,
                    'myanalytics': 'Basic',
                    'power_apps': 'Basic'
                }
            },
            'F3': {
                'email': {
                    'mailbox_size': '2 GB',
                    'archive': False,
                    'retention': False,
                    'dlp': False,
                    'encryption': False
                },
                'teams': {
                    'meetings': True,
                    'webinars': False,
                    'phone': False,
                    'audio_conferencing': False,
                    'recording': False,
                    'live_events': False
                },
                'security': {
                    'defender_o365_p1': False,
                    'azure_ad_p1': False,
                    'conditional_access': False,
                    'pim': False,
                    'insider_risk': False
                },
                'compliance': {
                    'ediscovery': False,
                    'data_governance': False,
                    'records_management': False,
                    'communication_compliance': False
                },
                'analytics': {
                    'power_bi_pro': False,
                    'myanalytics': False,
                    'power_apps': False
                }
            }
        }

        # Critical features that might prevent downgrade
        self.critical_features = {
            'E5_specific': [
                'defender_o365_p2',
                'pim',
                'insider_risk',
                'advanced_ediscovery',
                'communication_compliance',
                'power_bi_pro'
            ],
            'E3_specific': [
                'large_mailbox',
                'defender_o365_p1',
                'azure_ad_p1',
                'basic_ediscovery'
            ]
        }

        # License costs
        self.license_costs = {
            'E5': 38,
            'E3': 23,
            'F3': 10
        }

    def analyze_user_requirements(self, user_data):
        """Analyze user's actual feature requirements based on usage and needs"""
        requirements = {
            'security_level': 'basic',
            'compliance_level': 'basic',
            'collaboration_level': 'basic',
            'storage_needs': 'basic',
            'analytics_needs': 'none',
            'critical_features': []
        }

        # Analyze security requirements
        if user_data.get('handles_sensitive_data', False):
            requirements['security_level'] = 'advanced'
            requirements['critical_features'].append('defender_o365_p2')

        if user_data.get('manages_access', False):
            requirements['security_level'] = 'advanced'
            requirements['critical_features'].append('pim')

        # Analyze compliance requirements
        if user_data.get('legal_hold', False):
            requirements['compliance_level'] = 'advanced'
            requirements['critical_features'].append('advanced_ediscovery')

        if user_data.get('mailbox_size', 0) > 50:
            requirements['storage_needs'] = 'advanced'

        # Analyze collaboration needs
        if user_data.get('hosts_webinars', False):
            requirements['collaboration_level'] = 'advanced'

        # Analyze analytics needs
        if user_data.get('uses_power_bi', False):
            requirements['analytics_needs'] = 'advanced'
            requirements['critical_features'].append('power_bi_pro')

        return requirements

    def analyze_feature_usage(self, user_data):
        """Analyze which features are actually being used"""
        feature_usage = {}
        
        # Analyze email usage
        email_features = user_data.get('email_features', {})
        feature_usage['email'] = {
            'advanced_features': any([
                email_features.get('uses_encryption', False),
                email_features.get('uses_dlp', False),
                email_features.get('uses_retention', False)
            ]),
            'mailbox_size': email_features.get('mailbox_size', 0),
            'uses_archive': email_features.get('uses_archive', False)
        }

        # Analyze Teams usage
        teams_features = user_data.get('teams_features', {})
        feature_usage['teams'] = {
            'advanced_features': any([
                teams_features.get('hosts_webinars', False),
                teams_features.get('uses_phone', False),
                teams_features.get('uses_audio_conferencing', False)
            ]),
            'basic_features': teams_features.get('uses_meetings', False)
        }

        # Analyze security usage
        security_features = user_data.get('security_features', {})
        feature_usage['security'] = {
            'advanced_features': any([
                security_features.get('uses_pim', False),
                security_features.get('uses_insider_risk', False)
            ]),
            'basic_features': security_features.get('uses_conditional_access', False)
        }

        return feature_usage

    def suggest_optimal_license(self, user_data):
        """Generate license suggestion based on feature requirements and usage"""
        requirements = self.analyze_user_requirements(user_data)
        feature_usage = self.analyze_feature_usage(user_data)
        current_license = user_data.get('current_license')

        suggestion = {
            'user_id': user_data.get('user_id'),
            'current_license': current_license,
            'suggested_license': current_license,
            'monthly_savings': 0,
            'required_features': [],
            'unused_features': [],
            'justification': [],
            'risk_factors': []
        }

        # Determine minimum required license based on feature requirements
        if (requirements['security_level'] == 'advanced' or 
            requirements['compliance_level'] == 'advanced' or 
            requirements['analytics_needs'] == 'advanced'):
            min_required_license = 'E5'
        elif (requirements['security_level'] == 'basic' and 
              requirements['storage_needs'] == 'advanced'):
            min_required_license = 'E3'
        else:
            min_required_license = 'F3'

        # Check for potential downgrade
        if current_license == 'E5' and min_required_license != 'E5':
            unused_e5_features = self._get_unused_premium_features(feature_usage)
            if unused_e5_features:
                suggestion['suggested_license'] = 'E3'
                suggestion['monthly_savings'] = self.license_costs['E5'] - self.license_costs['E3']
                suggestion['unused_features'] = unused_e5_features
                suggestion['justification'].append(
                    f"User does not utilize E5-specific features: {', '.join(unused_e5_features)}"
                )

        elif current_license == 'E3' and min_required_license == 'F3':
            if not any(feature_usage['email']['advanced_features']):
                suggestion['suggested_license'] = 'F3'
                suggestion['monthly_savings'] = self.license_costs['E3'] - self.license_costs['F3']
                suggestion['justification'].append(
                    "User only requires basic email and Teams features"
                )

        # Calculate savings and assess risks
        if suggestion['suggested_license'] != current_license:
            suggestion['annual_savings'] = suggestion['monthly_savings'] * 12
            suggestion['risk_assessment'] = self._assess_downgrade_risks(
                current_license,
                suggestion['suggested_license'],
                requirements
            )

        return suggestion

    def _get_unused_premium_features(self, feature_usage):
        """Identify unused premium features"""
        unused = []
        if not feature_usage['security']['advanced_features']:
            unused.extend(['Advanced Threat Protection', 'Privileged Identity Management'])
        if not feature_usage['teams']['advanced_features']:
            unused.extend(['Audio Conferencing', 'Phone System'])
        return unused

    def _assess_downgrade_risks(self, current_license, suggested_license, requirements):
        """Assess risks associated with license downgrade"""
        risks = []
        if current_license == 'E5' and suggested_license == 'E3':
            if requirements['security_level'] == 'basic':
                risks.append({
                    'type': 'security',
                    'description': 'Loss of advanced security features',
                    'mitigation': 'Verify no sensitive data handling requirements'
                })
            if requirements['compliance_level'] == 'basic':
                risks.append({
                    'type': 'compliance',
                    'description': 'Loss of advanced compliance features',
                    'mitigation': 'Confirm no legal hold or advanced eDiscovery needs'
                })

        elif current_license == 'E3' and suggested_license == 'F3':
            if requirements['storage_needs'] == 'basic':
                risks.append({
                    'type': 'storage',
                    'description': 'Reduced mailbox size (2GB limit)',
                    'mitigation': 'Archive or clean up mailbox content'
                })

        return risks

    def generate_optimization_report(self, users_data):
        """Generate comprehensive optimization report"""
        report = {
            'total_users': len(users_data),
            'potential_savings': {
                'monthly': 0,
                'annual': 0
            },
            'suggested_changes': {
                'E5_to_E3': 0,
                'E3_to_F3': 0,
                'no_change': 0
            },
            'risk_distribution': {
                'low': 0,
                'medium': 0,
                'high': 0
            },
            'recommendations': []
        }

        for user_data in users_data:
            suggestion = self.suggest_optimal_license(user_data)
            report['recommendations'].append(suggestion)
            
            if suggestion['suggested_license'] != suggestion['current_license']:
                report['potential_savings']['monthly'] += suggestion['monthly_savings']
                if suggestion['current_license'] == 'E5':
                    report['suggested_changes']['E5_to_E3'] += 1
                elif suggestion['current_license'] == 'E3':
                    report['suggested_changes']['E3_to_F3'] += 1
            else:
                report['suggested_changes']['no_change'] += 1

        report['potential_savings']['annual'] = report['potential_savings']['monthly'] * 12

        return report
