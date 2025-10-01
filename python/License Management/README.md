# M365 License Management POC

A proof-of-concept tool for optimizing Microsoft 365 license management using Microsoft Graph API and machine learning techniques.

## Features

### 1. License Inventory Management
- Real-time tracking of available licenses
- Detailed view of license types and assignments
- Historical usage patterns

### 2. Usage Analysis
- User activity monitoring
- Service-specific usage patterns
- Inactive user identification
- Usage trend analysis

### 3. Cost Optimization
- Automated recommendations for license optimization
- Potential cost savings calculations
- License reallocation suggestions
- Underutilized license identification

### 4. API Endpoints

#### GET /licenses
- Retrieves all license subscriptions
- Shows available seats and assigned licenses
- Includes cost information

#### GET /users
- Lists all users with their license assignments
- Shows user activity status
- Displays license utilization metrics

#### GET /analysis
- Provides detailed license usage analysis
- Shows usage patterns and trends
- Identifies usage anomalies

#### GET /recommendations
- Generates optimization recommendations
- Calculates potential cost savings
- Suggests license reallocations
- Identifies inactive users

## Setup

### Prerequisites
- Python 3.8 or higher
- Microsoft 365 Admin access

### Installation

1. Clone the repository:
```bash
git clone [repository-url]
cd License Management
```

2. Install dependencies:
```bash
pip install -r requirements.txt
```

3. Run the application:
```bash
python app.py
```

On first run, you'll be prompted to authenticate:
1. A device code and URL will be displayed
2. Visit the URL in your browser
3. Enter the code to authenticate
4. Grant the necessary permissions

The application will securely cache your authentication token for future use.

The API will be available at `http://localhost:8000`

### API Documentation
Access the interactive API documentation at `http://localhost:8000/docs`

## Usage Examples

### Get License Overview
```python
import requests

response = requests.get('http://localhost:8000/licenses')
licenses = response.json()
print(f"Total licenses: {len(licenses)}")
```

### Get Optimization Recommendations
```python
import requests

response = requests.get('http://localhost:8000/recommendations')
recommendations = response.json()
print(f"Potential savings: ${recommendations['total_potential_savings']}")
```

## Security

The application uses Microsoft's secure device code flow for authentication:
- No credentials stored in files
- Supports Multi-Factor Authentication (MFA)
- Compliant with conditional access policies
- Tokens are securely cached and automatically renewed

## Future Enhancements

1. Machine Learning Integration
   - Predictive analytics for license needs
   - Automated usage pattern detection
   - Smart recommendations engine

2. Advanced Reporting
   - Custom report generation
   - Department-wise analytics
   - Cost allocation reporting

3. Automation Features
   - Automated license assignment
   - Scheduled optimization runs
   - Alert system for license utilization

4. UI Dashboard
   - Interactive visualization
   - Real-time monitoring
   - Custom report builder

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct and the process for submitting pull requests.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
