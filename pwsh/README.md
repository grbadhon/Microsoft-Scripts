# Microsoft Graph PowerShell Scripts Collection

A comprehensive collection of PowerShell scripts for Microsoft 365 administration and analytics using Microsoft Graph API.

## Prerequisites

Install the required Microsoft Graph PowerShell modules:

```powershell
Install-Module Microsoft.Graph.Authentication -Force
Install-Module Microsoft.Graph.Users -Force
Install-Module Microsoft.Graph.Identity.SignIns -Force
Install-Module Microsoft.Graph.Reports -Force
Install-Module Microsoft.Graph.Security -Force
Install-Module Microsoft.Graph.Teams -Force
Install-Module Microsoft.Graph.Sites -Force
Install-Module Microsoft.Graph.Files -Force
Install-Module Microsoft.Graph.Identity.DirectoryManagement -Force
```

## Version Information

### Current Version: 1.0.0
- Initial release of all scripts
- Comprehensive HTML reporting
- Full error handling
- Performance optimizations

### Version Compatibility
- PowerShell: 5.1 or higher
- Microsoft Graph SDK: 2.0.0 or higher
- Windows PowerShell or PowerShell Core
- Modern web browsers for reports

### Planned Updates
- Azure AD B2B collaboration management
- Microsoft 365 Groups automation
- Power Platform integration
- Enhanced security reporting

## Scripts Overview

### Security and Compliance
1. `Device-Compliance-Report.ps1`
   - Monitors device compliance states
   - Tracks security configurations
   - Generates compliance distribution charts
   - Identifies non-compliant devices

2. `Conditional-Access-Analyzer.ps1`
   - Analyzes conditional access policies
   - Detects policy conflicts and gaps
   - Provides policy effectiveness metrics
   - Generates recommendations

3. `Security-Alert-Monitor.ps1`
   - Tracks security incidents in real-time
   - Analyzes threat patterns
   - Monitors alert severity levels
   - Generates incident reports

4. `Identity-Risk-Manager.ps1`
   - Analyzes identity risks
   - Monitors MFA status
   - Tracks risky sign-ins
   - Provides risk management recommendations

### License and User Management
1. `License-Optimizer.ps1`
   - Analyzes license usage
   - Identifies inactive licenses
   - Calculates potential cost savings
   - Generates optimization recommendations

2. `User-Activity-Tracker.ps1`
   - Monitors user activity patterns
   - Tracks Teams and Email usage
   - Analyzes productivity metrics
   - Identifies inactive users

### Collaboration Tools Management
1. `Teams-Admin-Analytics.ps1`
   - Monitors Teams usage and activity
   - Tracks team membership
   - Analyzes channel usage
   - Shows teams distribution

2. `SharePoint-Site-Manager.ps1`
   - Analyzes site usage
   - Tracks storage consumption
   - Monitors site activity
   - Shows storage trends

3. `OneDrive-Manager.ps1`
   - Monitors storage usage
   - Tracks sharing patterns
   - Identifies large files
   - Shows storage alerts

### Reporting and Analytics
1. `Report-Generator.ps1` (Coming Soon)
   - Combines data from all scripts
   - Creates executive summaries
   - Generates trend analysis
   - Provides recommendations

### Automation and Scheduling
1. `Schedule-Manager.ps1` (Coming Soon)
   - Automates script execution
   - Manages report distribution
   - Handles error notifications
   - Maintains execution logs

### Data Management
1. `Data-Archiver.ps1` (Coming Soon)
   - Archives old reports
   - Manages data retention
   - Handles data cleanup
   - Maintains audit logs

### Integration Tools
1. `API-Integration.ps1` (Coming Soon)
   - Connects with other systems
   - Manages API tokens
   - Handles data synchronization
   - Provides webhook support

## Script Dependencies

### Required PowerShell Modules
```powershell
./Install-GraphModules.ps1
```

### External Dependencies
- Bootstrap 5.1.3
- Chart.js (latest)
- Modern web browser
- Internet connectivity

## Security Considerations

### Authentication
- Uses modern authentication
- Supports MFA
- Handles token management
- Secures credentials

### Data Protection
- No credential storage
- Secure report generation
- Data encryption support
- Audit logging

### Compliance
- GDPR considerations
- Data retention policies
- Access controls
- Audit capabilities

## Performance Optimization

### Batch Processing
- Efficient API calls
- Data pagination
- Memory management
- Resource optimization

### Caching
- Token caching
- Data caching
- Report caching
- Configuration caching

## Common Features
- Interactive HTML reports with Bootstrap styling
- Data visualization using Chart.js
- Comprehensive error handling
- Detailed logging and alerts
- Performance optimized code

## Report Features
Each script generates detailed HTML reports including:
- Interactive charts and graphs
- Tabulated data with sorting capabilities
- Color-coded alerts and warnings
- Trend analysis and recommendations
- Mobile-responsive design

## Usage

1. Install required modules (see Prerequisites)
2. Connect to Microsoft Graph:
```powershell
Connect-MgGraph -Scopes @(
    "Directory.Read.All",
    "Reports.Read.All",
    "User.Read.All",
    "AuditLog.Read.All"
)
```
3. Run desired script:
```powershell
.\Script-Name.ps1
```
4. View generated report in your default browser

## Best Practices
- Run scripts with appropriate permissions
- Review generated reports regularly
- Act on high-priority alerts
- Monitor storage and license usage
- Keep modules updated

## Maintenance
- Scripts automatically check for required modules
- Error handling includes detailed logging
- Reports are date-stamped for tracking
- Data is processed in batches for performance

## Support
For issues or enhancements:
1. Check error logs in script directory
2. Verify Microsoft Graph permissions
3. Ensure all required modules are installed
4. Check Microsoft Graph API status

## Contribution Guidelines

### Code Standards
- Follow PowerShell best practices
- Use consistent formatting
- Add proper documentation
- Include error handling

### Testing
- Unit tests
- Integration tests
- Performance tests
- Security tests

### Documentation
- Update README.md
- Maintain CHANGELOG.md
- Document known issues
- Update troubleshooting guide

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Microsoft Graph Team
- PowerShell Community
- Open Source Contributors
- Beta Testers
