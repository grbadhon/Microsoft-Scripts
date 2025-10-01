#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Identity.SignIns, Microsoft.Graph.Users

<#
.SYNOPSIS
    Generates a report of user sign-in activity and risk detections.
.DESCRIPTION
    This script retrieves user sign-in activities, analyzes risk patterns,
    and generates an HTML report with charts showing sign-in patterns and risk levels.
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
            "AuditLog.Read.All",
            "Directory.Read.All",
            "User.Read.All",
            "IdentityRiskEvent.Read.All"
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

# Function to get user sign-in activities
function Get-UserSignInActivities {
    param (
        [int]$DaysBack = 30
    )

    try {
        $startDate = (Get-Date).AddDays(-$DaysBack).ToString("yyyy-MM-dd")
        $signIns = Get-MgAuditLogSignIn -Filter "createdDateTime ge $startDate" -Top 1000
        return $signIns
    }
    catch {
        Write-Error "Failed to retrieve sign-in activities: $_"
        return $null
    }
}

# Function to get risk detections
function Get-RiskDetections {
    try {
        $riskDetections = Get-MgRiskDetection -Top 1000
        return $riskDetections
    }
    catch {
        Write-Error "Failed to retrieve risk detections: $_"
        return $null
    }
}

# Function to analyze sign-in data
function Analyze-SignInData {
    param (
        [Parameter(Mandatory = $true)]
        $SignIns,
        $RiskDetections
    )

    $analysis = @{
        TotalSignIns = $SignIns.Count
        SuccessfulSignIns = ($SignIns | Where-Object { $_.Status.ErrorCode -eq 0 }).Count
        FailedSignIns = ($SignIns | Where-Object { $_.Status.ErrorCode -ne 0 }).Count
        UniqueMFAMethods = $SignIns.AuthenticationDetails.AuthenticationMethod | Sort-Object -Unique
        RiskDetectionsCount = $RiskDetections.Count
        RiskLevels = @{}
    }

    # Analyze risk levels
    foreach ($detection in $RiskDetections) {
        if ($null -eq $analysis.RiskLevels[$detection.RiskLevel]) {
            $analysis.RiskLevels[$detection.RiskLevel] = 1
        }
        else {
            $analysis.RiskLevels[$detection.RiskLevel]++
        }
    }

    return $analysis
}

# Function to generate HTML report with charts
function Generate-HTMLReport {
    param (
        [Parameter(Mandatory = $true)]
        $Analysis
    )

    $reportPath = Join-Path $PSScriptRoot "SignInActivityReport.html"
    $reportDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    # Prepare chart data
    $signInData = "[$($Analysis.SuccessfulSignIns), $($Analysis.FailedSignIns)]"
    $riskLabels = "'$(($Analysis.RiskLevels.Keys -join "','"))'"
    $riskData = "[$($Analysis.RiskLevels.Values -join ',')]"

    $html = @"
<!DOCTYPE html>
<html>
<head>
    <title>User Sign-in Activity Report</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
    <div class="container mt-4">
        <h1>User Sign-in Activity Report</h1>
        <p class="text-muted">Report generated on $reportDate</p>

        <div class="row">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Sign-in Status Distribution</h5>
                        <canvas id="signInChart"></canvas>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Risk Level Distribution</h5>
                        <canvas id="riskChart"></canvas>
                    </div>
                </div>
            </div>
        </div>

        <div class="row mt-4">
            <div class="col-12">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Summary</h5>
                        <ul>
                            <li>Total Sign-ins: $($Analysis.TotalSignIns)</li>
                            <li>Successful Sign-ins: $($Analysis.SuccessfulSignIns)</li>
                            <li>Failed Sign-ins: $($Analysis.FailedSignIns)</li>
                            <li>Risk Detections: $($Analysis.RiskDetectionsCount)</li>
                            <li>MFA Methods Used: $($Analysis.UniqueMFAMethods -join ', ')</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Sign-in Status Chart
        new Chart(document.getElementById('signInChart'), {
            type: 'pie',
            data: {
                labels: ['Successful', 'Failed'],
                datasets: [{
                    data: $signInData,
                    backgroundColor: ['#28a745', '#dc3545']
                }]
            }
        });

        // Risk Level Chart
        new Chart(document.getElementById('riskChart'), {
            type: 'bar',
            data: {
                labels: [$riskLabels],
                datasets: [{
                    label: 'Risk Detections',
                    data: $riskData,
                    backgroundColor: '#17a2b8'
                }]
            },
            options: {
                scales: {
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });
    </script>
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

    # Get sign-in and risk data
    $signIns = Get-UserSignInActivities -DaysBack 30
    $riskDetections = Get-RiskDetections

    if ($null -ne $signIns) {
        # Analyze data and generate report
        $analysis = Analyze-SignInData -SignIns $signIns -RiskDetections $riskDetections
        $reportPath = Generate-HTMLReport -Analysis $analysis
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
