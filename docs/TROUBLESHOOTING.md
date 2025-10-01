# Microsoft Graph Scripts Troubleshooting Guide

## Common Issues and Solutions

### Authentication Issues

1. **Connection Failed**
   ```
   Failed to connect to Microsoft Graph: [401] Unauthorized
   ```
   Solutions:
   - Verify your credentials
   - Check if your account has MFA enabled
   - Ensure you have the required permissions
   - Try clearing token cache: `Clear-MgContext`

2. **Permission Issues**
   ```
   [403] Forbidden - Insufficient privileges
   ```
   Solutions:
   - Request additional permissions from your admin
   - Check required permissions in script headers
   - Use `Connect-MgGraph` with explicit scopes

### Module Issues

1. **Module Not Found**
   ```
   The term 'Connect-MgGraph' is not recognized
   ```
   Solutions:
   - Run `Install-GraphModules.ps1` located in `pwsh/M365/`
   - Install specific module: `Install-Module Microsoft.Graph.Authentication`
   - Check PowerShell version: `$PSVersionTable.PSVersion`

2. **Module Version Conflicts**
   ```
   Multiple versions of module found
   ```
   Solutions:
   - Uninstall older versions: `Uninstall-Module -Name "Module" -Version "OldVersion"`
   - Update module: `Update-Module -Name "Module"`
   - Use specific version: `Import-Module -Name "Module" -RequiredVersion "Version"`

### Report Generation Issues

1. **HTML Report Not Generated**
   ```
   Access to path denied
   ```
   Solutions:
   - Check write permissions in script directory (`pwsh/M365/`)
   - Run PowerShell as administrator
   - Verify path exists
   - Close any open report files

2. **Charts Not Displaying**
   ```
   Chart.js not loading
   ```
   Solutions:
   - Check internet connectivity (for CDN)
   - Verify HTML file integrity
   - Try different browser
   - Check browser console for errors

### Performance Issues

1. **Script Running Slowly**
   ```
   Operation timed out
   ```
   Solutions:
   - Reduce date range in reports
   - Add `-Top` parameter to limit results
   - Use batch operations where possible
   - Check network connectivity

2. **Memory Issues**
   ```
   Out of memory exception
   ```
   Solutions:
   - Process data in smaller batches
   - Clear variables: `Remove-Variable -Name "*"`
   - Increase PowerShell memory limit
   - Close unused applications

### Data Collection Issues

1. **Missing Data**
   ```
   No data returned from Graph API
   ```
   Solutions:
   - Verify data exists in M365
   - Check date ranges
   - Confirm user/site exists
   - Review API permissions

2. **Incorrect Data**
   ```
   Data mismatch with M365 Admin Center
   ```
   Solutions:
   - Allow time for data sync
   - Clear cache: `Clear-MgContext`
   - Verify time zones
   - Check filtering parameters

## Script Locations

### PowerShell Scripts
- Azure scripts are located in `pwsh/Azure/`
- Microsoft 365 scripts are located in `pwsh/M365/`:
  - Identity management: `pwsh/M365/entra id/`
  - Exchange management: `pwsh/M365/exchange/`
  - License management: `pwsh/M365/licensing/`
  - OneDrive management: `pwsh/M365/onedrive/`

## Documentation Structure

All documentation is now located directly in the `docs/` directory:
- `docs/CHANGELOG.md`: Version history and changes
- `docs/TROUBLESHOOTING.md`: This troubleshooting guide

The main README file is located at the root:
- `README.md`: Main documentation and getting started guide

## Diagnostic Tools

### Connection Test
```powershell
# Test Graph connection
Connect-MgGraph -Scopes "User.Read.All"
Get-MgContext | Select-Object Account, Scopes
```

### Permission Test
```powershell
# Check current permissions
(Get-MgContext).Scopes
```

### Module Version Check
```powershell
# List installed Graph modules
Get-Module Microsoft.Graph* -ListAvailable | 
    Sort-Object Name | 
    Format-Table Name, Version
```

### Report Path Test
```powershell
# Test report directory access
$reportPath = Join-Path $PSScriptRoot "Report.html"
Test-Path -Path (Split-Path $reportPath) -PathType Container
```

## Logging and Debugging

### Enable Verbose Logging
```powershell
$VerbosePreference = "Continue"
Start-Transcript -Path "debug_log.txt"
```

### Check Error Details
```powershell
$Error[0] | Select-Object -Property *
$Error[0].Exception.Message
```

## Best Practices

1. **Before Running Scripts**
   - Update all modules
   - Clear browser cache
   - Close unused applications
   - Check system resources

2. **During Execution**
   - Monitor PowerShell console
   - Check error messages
   - Review generated logs
   - Monitor system resources

3. **After Completion**
   - Review generated reports
   - Check error logs
   - Clear sensitive data
   - Document any issues

## Getting Help

1. Check script documentation
2. Review error messages
3. Search Microsoft Graph documentation
4. Contact your system administrator
5. Check Microsoft 365 service health
