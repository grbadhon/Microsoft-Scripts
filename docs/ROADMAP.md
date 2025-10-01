# Microsoft Scripts Development Roadmap

## Current Status

### PowerShell Scripts (pwsh/)

#### Microsoft 365 (M365/)
##### Entra ID Scripts
- ✅ `Get-ConditionalAccessPolicies.ps1`
  - Analyzes Conditional Access policies
  - Generates HTML reports with recommendations
  - Future: Add policy template suggestions

- ✅ `Get-UserSignInActivity.ps1`
  - Monitors sign-in patterns
  - Tracks risk detections
  - Future: Add alerting capabilities

- ✅ `Get-PrivilegedRoleReport.ps1`
  - Analyzes privileged role assignments
  - Provides security recommendations
  - Future: Add PIM integration

## Planned Development

### Phase 1: Entra ID Enhancement (Q1 2024)
- [ ] `Get-MFAStatus.ps1`
  - MFA adoption reporting
  - Security defaults analysis
  - Per-user MFA status

- [ ] `Get-GuestUserAnalysis.ps1`
  - Guest user inventory
  - Access review recommendations
  - Inactive guest cleanup

- [ ] `Get-LicenseAssignmentReport.ps1`
  - License usage analysis
  - Cost optimization
  - Group-based licensing review

### Phase 2: Exchange Online Integration (Q2 2024)
- [ ] Mailbox access and delegation
- [ ] Calendar permissions
- [ ] Distribution group management
- [ ] Mail flow rules analysis

### Phase 3: SharePoint and OneDrive (Q3 2024)
- [ ] Site permissions audit
- [ ] External sharing analysis
- [ ] Storage usage optimization
- [ ] Retention policy review

### Phase 4: Teams Management (Q4 2024)
- [ ] Teams governance reporting
- [ ] Guest access audit
- [ ] Teams lifecycle management
- [ ] Meeting policy compliance

## Future Considerations

### Code Organization
- [ ] Consider modular approach
  - Separate core functions
  - Reusable reporting templates
  - Shared utility functions

### Automation
- [ ] Scheduled execution
- [ ] Email report delivery
- [ ] Alert integration
- [ ] Dashboard development

### Security Enhancements
- [ ] Certificate-based authentication
- [ ] Secure secret management
- [ ] Audit logging
- [ ] RBAC integration

### Documentation
- [ ] Script usage examples
- [ ] Parameter documentation
- [ ] Best practices guide
- [ ] Troubleshooting guide updates

## Feature Requests
- [ ] Azure Resource Management
- [ ] Cost Analysis Reports
- [ ] Compliance Status Reports
- [ ] Integration with Power BI

## Notes
- All dates are tentative and subject to change
- Priority may shift based on business needs
- Community feedback welcome
- Security and performance improvements ongoing

## Contributing
If you'd like to contribute:
1. Review the roadmap
2. Check for existing scripts
3. Follow established patterns
4. Submit pull requests with documentation
