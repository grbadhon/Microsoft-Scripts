# Changelog

All notable changes to the Microsoft Scripts collection will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.3] - 2023-11-14

### Added
- M365 License Management POC implementation
  - FastAPI-based REST API for license management
  - Microsoft Graph API integration for license data
  - License usage analysis engine
  - Cost optimization recommendations
  - Basic usage pattern detection
  - API endpoints for licenses, users, analysis, and recommendations
  - Environment configuration setup
  - Comprehensive README documentation

### Changed
- Updated project structure to include License Management POC
- Enhanced documentation with setup instructions and usage examples

### Technical Details
- Added new dependencies:
  - msgraph-core==0.2.2
  - azure-identity==1.7.0
  - pandas==2.1.0
  - plotly==5.18.0
  - dash==2.14.0
  - scikit-learn==1.3.0
  - fastapi==0.104.1
  - uvicorn==0.24.0

## [1.0.2] - 2024-01-18

### Changed
- Simplified documentation structure
  - Removed `graph` subdirectory from docs
  - Consolidated documentation at root docs level
  - Documentation files now directly under `docs/`
    - CHANGELOG.md
    - TROUBLESHOOTING.md

## [1.0.1] - 2024-01-18

### Changed
- Reorganized directory structure
  - Moved documentation to root level
  - Updated file paths and references
  - Created new root README.md
  - Restructured PowerShell scripts into Azure and M365 categories

### Directory Structure Updates
- PowerShell scripts now organized under:
  - `pwsh/Azure/` for Azure-related scripts
  - `pwsh/M365/` for Microsoft 365 scripts
    - `entra id/` for identity management
    - `exchange/` for Exchange Online
    - `licensing/` for license management
    - `onedrive/` for OneDrive management
- Documentation moved to root level under `docs/`

## [1.0.0] - 2024-01-17

### Added
- Initial release of all core scripts
- Comprehensive HTML reporting system
- Chart.js integration for visualizations
- Bootstrap 5.1.3 for modern UI
- Error handling and logging
- Performance optimizations

#### Security and Compliance
- `Device-Compliance-Report.ps1` for device monitoring
- `Conditional-Access-Analyzer.ps1` for policy analysis
- `Security-Alert-Monitor.ps1` for threat tracking
- `Identity-Risk-Manager.ps1` for risk management

#### License and User Management
- `License-Optimizer.ps1` for license tracking
- `User-Activity-Tracker.ps1` for usage monitoring

#### Collaboration Tools Management
- `Teams-Admin-Analytics.ps1` for Teams insights
- `SharePoint-Site-Manager.ps1` for site management
- `OneDrive-Manager.ps1` for storage analysis

### Documentation
- README.md with comprehensive documentation
- TROUBLESHOOTING.md for common issues
- Installation and usage guides
- Security considerations
- Performance optimization tips

### Development
- `Install-GraphModules.ps1` for easy setup
- Error handling framework
- Logging system
- Performance optimization

## [Upcoming] - 1.1.0

### Planned
- Azure AD B2B collaboration management
- Microsoft 365 Groups automation
- Power Platform integration
- Enhanced security reporting
- Report aggregation
- Automated scheduling
- Data archiving
- API integrations

### Under Development
- `Report-Generator.ps1`
- `Schedule-Manager.ps1`
- `Data-Archiver.ps1`
- `API-Integration.ps1`

## [Future] - 2.0.0

### Considering
- Real-time monitoring
- AI-powered insights
- Custom report templates
- Mobile app integration
- Cross-tenant management
- Advanced automation
- Compliance reporting
- Cost optimization
