# License-Optimizer.ps1
# This script analyzes license usage and provides optimization recommendations

# Required modules
#Requires -Modules Microsoft.Graph.Authentication
#Requires -Modules Microsoft.Graph.Users.Actions
#Requires -Modules Microsoft.Graph.Identity.DirectoryManagement
#Requires -Modules Microsoft.Graph.Users

# Function to connect to Microsoft Graph with required permissions
function Connect-ToGraph {
    $requiredScopes = @(
        "Directory.Read.All",
        "Organization.Read.All",
        "User.Read.All",
        "Reports.Read.All"
    )
    
    try {
        Connect-MgGraph -Scopes $requiredScopes
        Write-Host "Successfully connected to Microsoft Graph" -ForegroundColor Green
    }
    catch {
        Write-Error "Failed to connect to Microsoft Graph: $_"
        exit
    }
}

# Function to analyze license usage
function Get-LicenseAnalysis {
    try {
        # Get all subscribed SKUs
        $subscriptions = Get-MgSubscribedSku -All
        
        $licenseAnalysis = @()
        
        foreach ($sub in $subscriptions) {
            # Get users with this license
            $users = Get-MgUser -Filter "assignedLicenses/any(x:x/skuId eq $($sub.SkuId))" -All
            
            # Get last sign-in for each user
            $userDetails = @()
            foreach ($user in $users) {
                $signIns = Get-MgAuditLogSignIn -Filter "userId eq '$($user.Id)'" -Top 1
                $lastSignIn = if ($signIns) { $signIns.CreatedDateTime } else { $null }
                
                $userDetails += @{
                    UserPrincipalName = $user.UserPrincipalName
                    DisplayName = $user.DisplayName
                    LastSignIn = $lastSignIn
                    Department = $user.Department
                    JobTitle = $user.JobTitle
                    AccountEnabled = $user.AccountEnabled
                }
            }
            
            # Calculate usage metrics
            $inactiveUsers = ($userDetails | Where-Object { 
                $_.LastSignIn -eq $null -or 
                $_.LastSignIn -lt (Get-Date).AddDays(-30)
            }).Count
            
            $disabledUsers = ($userDetails | Where-Object { -not $_.AccountEnabled }).Count
            
            $licenseStats = @{
                SkuId = $sub.SkuId
                SkuPartNumber = $sub.SkuPartNumber
                ProductName = Get-ProductName $sub.SkuPartNumber
                TotalUnits = $sub.PrepaidUnits.Enabled
                UsedUnits = $sub.ConsumedUnits
                AvailableUnits = $sub.PrepaidUnits.Enabled - $sub.ConsumedUnits
                InactiveUsers = $inactiveUsers
                DisabledUsers = $disabledUsers
                MonthlyWaste = $inactiveUsers * (Get-LicenseCost $sub.SkuPartNumber)
                Users = $userDetails
            }
            
            $licenseAnalysis += $licenseStats
        }
        
        return $licenseAnalysis
    }
    catch {
        Write-Error "Failed to analyze license usage: $_"
        return $null
    }
}

# Helper function to get friendly product names
function Get-ProductName {
    param ($SkuPartNumber)
    
    $productNames = @{
        "O365_BUSINESS_PREMIUM" = "Microsoft 365 Business Premium"
        "ENTERPRISEPREMIUM" = "Office 365 E5"
        "ENTERPRISESTANDARD" = "Office 365 E3"
        "ENTERPRISEPACK" = "Office 365 E1"
        "MCOSTANDARD" = "Teams Phone Standard"
        "POWER_BI_PRO" = "Power BI Pro"
        "PROJECTPROFESSIONAL" = "Project Plan 3"
        "VISIOONLINE_PLAN1" = "Visio Plan 1"
    }
    
    return $productNames[$SkuPartNumber] ?? $SkuPartNumber
}

# Helper function to get estimated license costs (USD)
function Get-LicenseCost {
    param ($SkuPartNumber)
    
    $licenseCosts = @{
        "O365_BUSINESS_PREMIUM" = 22
        "ENTERPRISEPREMIUM" = 57
        "ENTERPRISESTANDARD" = 23
        "ENTERPRISEPACK" = 10
        "MCOSTANDARD" = 8
        "POWER_BI_PRO" = 10
        "PROJECTPROFESSIONAL" = 30
        "VISIOONLINE_PLAN1" = 5
    }
    
    return $licenseCosts[$SkuPartNumber] ?? 20  # Default to $20 if unknown
}

# Function to generate HTML report
function Generate-HTMLReport {
    param (
        $LicenseData
    )

    $reportDate = Get-Date -Format "yyyy-MM-dd HH:mm"
    $computerName = $env:COMPUTERNAME
    $reportPath = "$env:USERPROFILE\Desktop\LicenseOptimizationReport_${computerName}_${reportDate}.html"

    $htmlHeader = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>License Optimization Analysis</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .gradient-header {
            background: linear-gradient(45deg, #2E3192, #1BFFFF);
            color: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
        }
        .card {
            margin-bottom: 20px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }
        .waste-high { color: #dc3545; font-weight: bold; }
        .waste-medium { color: #ffc107; }
        .waste-low { color: #28a745; }
    </style>
</head>
<body class="container-fluid p-4">
"@

    # Calculate total statistics
    $totalLicenses = ($LicenseData | Measure-Object -Property TotalUnits -Sum).Sum
    $totalUsed = ($LicenseData | Measure-Object -Property UsedUnits -Sum).Sum
    $totalWaste = ($LicenseData | Measure-Object -Property MonthlyWaste -Sum).Sum
    $totalInactive = ($LicenseData | Measure-Object -Property InactiveUsers -Sum).Sum

    $htmlBody = @"
    <div class="gradient-header">
        <h1>License Optimization Analysis</h1>
        <p>Generated on $reportDate for $computerName</p>
    </div>

    <div class="row">
        <div class="col-md-6">
            <div class="card">
                <div class="card-body">
                    <h5 class="card-title">License Usage Overview</h5>
                    <canvas id="usageChart"></canvas>
                </div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="card">
                <div class="card-body">
                    <h5 class="card-title">Cost Analysis</h5>
                    <table class="table table-striped">
                        <tr><td>Total Licenses</td><td>$totalLicenses</td></tr>
                        <tr><td>Used Licenses</td><td>$totalUsed</td></tr>
                        <tr><td>Inactive Users</td><td class="waste-high">$totalInactive</td></tr>
                        <tr><td>Estimated Monthly Waste</td><td class="waste-high">$${totalWaste}</td></tr>
                        <tr><td>Estimated Annual Waste</td><td class="waste-high">$${($totalWaste * 12)}</td></tr>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <div class="card mt-4">
        <div class="card-body">
            <h5 class="card-title">License Details</h5>
            <div class="table-responsive">
                <table class="table table-striped">
                    <thead>
                        <tr>
                            <th>Product</th>
                            <th>Total</th>
                            <th>Used</th>
                            <th>Available</th>
                            <th>Inactive Users</th>
                            <th>Monthly Waste</th>
                            <th>Optimization Potential</th>
                        </tr>
                    </thead>
                    <tbody>
"@

    foreach ($license in $LicenseData) {
        $wasteClass = if ($license.MonthlyWaste -gt 1000) {
            "waste-high"
        } elseif ($license.MonthlyWaste -gt 500) {
            "waste-medium"
        } else {
            "waste-low"
        }
        
        $optimizationTips = @()
        if ($license.InactiveUsers -gt 0) {
            $optimizationTips += "Review $($license.InactiveUsers) inactive users"
        }
        if ($license.DisabledUsers -gt 0) {
            $optimizationTips += "Reclaim $($license.DisabledUsers) disabled accounts"
        }
        if ($license.AvailableUnits -gt 10) {
            $optimizationTips += "Consider reducing unused licenses"
        }
        
        $htmlBody += @"
                        <tr>
                            <td>$($license.ProductName)</td>
                            <td>$($license.TotalUnits)</td>
                            <td>$($license.UsedUnits)</td>
                            <td>$($license.AvailableUnits)</td>
                            <td>$($license.InactiveUsers)</td>
                            <td class="$wasteClass">$${$license.MonthlyWaste}</td>
                            <td>$($optimizationTips -join "<br>")</td>
                        </tr>
"@
    }

    $htmlFooter = @"
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script>
        const ctx = document.getElementById('usageChart').getContext('2d');
        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: ['Active', 'Inactive', 'Available'],
                datasets: [{
                    data: [$($totalUsed - $totalInactive), $totalInactive, $($totalLicenses - $totalUsed)],
                    backgroundColor: ['#28a745', '#dc3545', '#6c757d']
                }]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: {
                        position: 'bottom'
                    }
                }
            }
        });
    </script>
</body>
</html>
"@

    $fullReport = $htmlHeader + $htmlBody + $htmlFooter
    $fullReport | Out-File -FilePath $reportPath -Encoding UTF8
    return $reportPath
}

# Main execution
try {
    Write-Host "Connecting to Microsoft Graph..."
    Connect-ToGraph

    Write-Host "Analyzing license usage..."
    $licenseAnalysis = Get-LicenseAnalysis

    if ($licenseAnalysis) {
        Write-Host "Generating HTML report..."
        $reportPath = Generate-HTMLReport -LicenseData $licenseAnalysis
        
        Write-Host "Opening report in Chrome..."
        Start-Process "chrome.exe" -ArgumentList $reportPath
        
        Write-Host "Report generated successfully at: $reportPath" -ForegroundColor Green
    }
}
catch {
    Write-Error "Script execution failed: $_"
}
