#Requires -Modules Microsoft.Graph.Identity.SignIns, Microsoft.Graph.Authentication

<#
.SYNOPSIS
    Retrieves and analyzes Conditional Access Policies from Microsoft Entra ID.
.DESCRIPTION
    This script gets all Conditional Access Policies, analyzes their configuration,
    and generates an HTML report with policy details and potential recommendations.
.NOTES
    Version:        1.0
    Author:         Your Organization
    Creation Date:  2024-01-18
    License:        MIT
#>

# Function to initialize Microsoft Graph connection
function Connect-ToGraph {
    try {
        $requiredScopes = @(
            "Policy.Read.All",
            "Directory.Read.All",
            "Reports.Read.All"
        )
        
        Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Cyan
        Connect-MgGraph -Scopes $requiredScopes
        Select-MgProfile -Name "beta"
    }
    catch {
        Write-Error "Failed to connect to Microsoft Graph: $_"
        exit 1
    }
}

# Function to get all Conditional Access Policies
function Get-AllCAPolicies {
    try {
        $policies = Get-MgIdentityConditionalAccessPolicy
        return $policies
    }
    catch {
        Write-Error "Failed to retrieve Conditional Access Policies: $_"
        return $null
    }
}

# Function to analyze policy configuration
function Analyze-CAPolicy {
    param (
        [Parameter(Mandatory = $true)]
        $Policy
    )

    $analysis = @{
        Name = $Policy.DisplayName
        State = $Policy.State
        Recommendations = @()
    }

    # Check for best practices
    if ($Policy.State -eq "disabled") {
        $analysis.Recommendations += "Policy is currently disabled - consider enabling or removing if not needed"
    }

    if ($null -eq $Policy.Conditions.Applications.IncludeApplications) {
        $analysis.Recommendations += "No applications specified in conditions - review policy scope"
    }

    if ($null -eq $Policy.Conditions.Users.ExcludeUsers -and $null -eq $Policy.Conditions.Users.ExcludeGroups) {
        $analysis.Recommendations += "Consider adding break-glass account exclusions"
    }

    return $analysis
}

# Function to generate HTML report
function Generate-HTMLReport {
    param (
        [Parameter(Mandatory = $true)]
        $PolicyAnalysis
    )

    $reportPath = Join-Path $PSScriptRoot "ConditionalAccessReport.html"
    $reportDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    $html = @"
<!DOCTYPE html>
<html>
<head>
    <title>Conditional Access Policy Analysis</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-4">
        <h1>Conditional Access Policy Analysis</h1>
        <p class="text-muted">Report generated on $reportDate</p>
        
        <div class="table-responsive">
            <table class="table table-striped">
                <thead>
                    <tr>
                        <th>Policy Name</th>
                        <th>State</th>
                        <th>Recommendations</th>
                    </tr>
                </thead>
                <tbody>
"@

    foreach ($analysis in $PolicyAnalysis) {
        $html += @"
                    <tr>
                        <td>$($analysis.Name)</td>
                        <td>$($analysis.State)</td>
                        <td>
                            <ul>
"@
        foreach ($recommendation in $analysis.Recommendations) {
            $html += @"
                                <li>$recommendation</li>
"@
        }
        $html += @"
                            </ul>
                        </td>
                    </tr>
"@
    }

    $html += @"
                </tbody>
            </table>
        </div>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
"@

    $html | Out-File -FilePath $reportPath -Encoding UTF8
    return $reportPath
}

# Main script execution
try {
    # Connect to Microsoft Graph
    Connect-ToGraph

    # Get and analyze policies
    $policies = Get-AllCAPolicies
    if ($null -ne $policies) {
        $analysisResults = @()
        foreach ($policy in $policies) {
            $analysisResults += Analyze-CAPolicy -Policy $policy
        }

        # Generate and open report
        $reportPath = Generate-HTMLReport -PolicyAnalysis $analysisResults
        Write-Host "Report generated successfully at: $reportPath" -ForegroundColor Green
        Start-Process $reportPath
    }
}
catch {
    Write-Error "Script execution failed: $_"
}
finally {
    Disconnect-MgGraph
}
