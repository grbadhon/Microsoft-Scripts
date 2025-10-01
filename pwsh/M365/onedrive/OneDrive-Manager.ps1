# OneDrive Management Script
# Author: Cascade
# Version: 1.0
# Description: Comprehensive OneDrive management and analytics using Microsoft Graph API

# Import required modules
Import-Module Microsoft.Graph.Authentication
Import-Module Microsoft.Graph.Users
Import-Module Microsoft.Graph.Reports
Import-Module Microsoft.Graph.Files

# Function to connect to Microsoft Graph
function Connect-ToGraph {
    try {
        Connect-MgGraph -Scopes @(
            "Files.Read.All",
            "Files.ReadWrite.All",
            "Reports.Read.All",
            "User.Read.All",
            "Sites.Read.All"
        )
        Write-Host "Successfully connected to Microsoft Graph" -ForegroundColor Green
    }
    catch {
        Write-Error "Failed to connect to Microsoft Graph: $_"
        exit
    }
}

# Function to get OneDrive usage metrics
function Get-OneDriveUsage {
    param (
        [int]$Days = 30
    )
    
    try {
        $report = Get-MgReportOneDriveUsageAccountDetail -Period "D$Days"
        $metrics = $report | ConvertFrom-Csv
        return $metrics
    }
    catch {
        Write-Error "Failed to get OneDrive usage metrics: $_"
        return $null
    }
}

# Function to analyze OneDrive storage and sharing
function Get-OneDriveAnalysis {
    try {
        $users = Get-MgUser -All
        $oneDriveAnalysis = @()
        
        foreach ($user in $users) {
            try {
                $drive = Get-MgUserDrive -UserId $user.Id
                if ($drive) {
                    $quota = Get-MgDrive -DriveId $drive.Id | Select-Object -ExpandProperty Quota
                    $sharedItems = Get-MgDriveSharedItem -DriveId $drive.Id -All
                    
                    $oneDriveAnalysis += [PSCustomObject]@{
                        UserPrincipalName = $user.UserPrincipalName
                        DisplayName = $user.DisplayName
                        StorageUsed = [math]::Round($quota.Used / 1GB, 2)  # Convert to GB
                        StorageTotal = [math]::Round($quota.Total / 1GB, 2)  # Convert to GB
                        StoragePercentage = [math]::Round(($quota.Used / $quota.Total) * 100, 2)
                        SharedItemCount = $sharedItems.Count
                        LastActivityDateTime = $user.SignInActivity.LastSignInDateTime
                    }
                }
            }
            catch {
                Write-Warning "Failed to get OneDrive info for user $($user.UserPrincipalName): $_"
            }
        }
        return $oneDriveAnalysis
    }
    catch {
        Write-Error "Failed to analyze OneDrive usage: $_"
        return $null
    }
}

# Function to generate HTML report
function New-OneDriveReport {
    param (
        [array]$UsageMetrics,
        [array]$OneDriveAnalysis
    )
    
    $reportDate = Get-Date -Format "yyyy-MM-dd HH:mm"
    $htmlHeader = @"
<!DOCTYPE html>
<html>
<head>
    <title>OneDrive Management Report</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body class="container mt-4">
    <h1>OneDrive Management Report</h1>
    <p class="text-muted">Generated on: $reportDate</p>
"@

    $htmlBody = @"
    <div class="row">
        <div class="col-md-6">
            <div class="card">
                <div class="card-header">
                    <h3>Storage Usage Overview</h3>
                </div>
                <div class="card-body">
                    <canvas id="storageChart"></canvas>
                </div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="card">
                <div class="card-header">
                    <h3>Sharing Analysis</h3>
                </div>
                <div class="card-body">
                    <canvas id="sharingChart"></canvas>
                </div>
            </div>
        </div>
    </div>

    <div class="row mt-4">
        <div class="col-12">
            <div class="card">
                <div class="card-header">
                    <h3>Storage Alerts</h3>
                </div>
                <div class="card-body">
                    <div class="alert alert-warning">
                        <h4>High Storage Usage (>80%)</h4>
                        <ul>
$(
    $highUsage = $OneDriveAnalysis | Where-Object { $_.StoragePercentage -gt 80 }
    $highUsage | ForEach-Object {
        "                            <li>$($_.DisplayName) ($($_.UserPrincipalName)) - $($_.StoragePercentage)%</li>"
    }
)
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="row mt-4">
        <div class="col-12">
            <div class="card">
                <div class="card-header">
                    <h3>OneDrive Details</h3>
                </div>
                <div class="card-body">
                    <table class="table table-striped">
                        <thead>
                            <tr>
                                <th>User</th>
                                <th>Storage Used (GB)</th>
                                <th>Total Storage (GB)</th>
                                <th>Usage %</th>
                                <th>Shared Items</th>
                                <th>Last Activity</th>
                            </tr>
                        </thead>
                        <tbody>
"@

    foreach ($drive in $OneDriveAnalysis) {
        $htmlBody += @"
                            <tr>
                                <td>$($drive.DisplayName)<br><small class="text-muted">$($drive.UserPrincipalName)</small></td>
                                <td>$($drive.StorageUsed)</td>
                                <td>$($drive.StorageTotal)</td>
                                <td>
                                    <div class="progress">
                                        <div class="progress-bar $($drive.StoragePercentage -gt 80 ? 'bg-danger' : 'bg-success')" 
                                             role="progressbar" 
                                             style="width: $($drive.StoragePercentage)%"
                                             aria-valuenow="$($drive.StoragePercentage)" 
                                             aria-valuemin="0" 
                                             aria-valuemax="100">$($drive.StoragePercentage)%</div>
                                    </div>
                                </td>
                                <td>$($drive.SharedItemCount)</td>
                                <td>$($drive.LastActivityDateTime)</td>
                            </tr>
"@
    }

    $htmlFooter = @"
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Storage Usage Chart
        new Chart(document.getElementById('storageChart'), {
            type: 'bar',
            data: {
                labels: $($OneDriveAnalysis | Select-Object -ExpandProperty DisplayName | ConvertTo-Json),
                datasets: [{
                    label: 'Storage Used (GB)',
                    data: $($OneDriveAnalysis | Select-Object -ExpandProperty StorageUsed | ConvertTo-Json),
                    backgroundColor: '#007bff'
                }]
            },
            options: {
                responsive: true,
                scales: {
                    y: {
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'GB'
                        }
                    }
                }
            }
        });

        // Sharing Analysis Chart
        new Chart(document.getElementById('sharingChart'), {
            type: 'scatter',
            data: {
                datasets: [{
                    label: 'Storage vs Shared Items',
                    data: [
$(
    $OneDriveAnalysis | ForEach-Object {
        "                        { x: $($_.StorageUsed), y: $($_.SharedItemCount) },"
    }
)
                    ],
                    backgroundColor: '#28a745'
                }]
            },
            options: {
                responsive: true,
                scales: {
                    x: {
                        title: {
                            display: true,
                            text: 'Storage Used (GB)'
                        }
                    },
                    y: {
                        title: {
                            display: true,
                            text: 'Shared Items'
                        }
                    }
                }
            }
        });
    </script>
</body>
</html>
"@

    $htmlReport = $htmlHeader + $htmlBody + $htmlFooter
    $reportPath = Join-Path $PSScriptRoot "OneDriveReport_$(Get-Date -Format 'yyyyMMdd').html"
    $htmlReport | Out-File -FilePath $reportPath -Encoding UTF8
    return $reportPath
}

# Function to find large files
function Get-LargeFiles {
    param (
        [int]$MinimumSizeMB = 100
    )
    
    try {
        $users = Get-MgUser -All
        $largeFiles = @()
        
        foreach ($user in $users) {
            try {
                $drive = Get-MgUserDrive -UserId $user.Id
                if ($drive) {
                    $items = Get-MgDriveRootChild -DriveId $drive.Id -All | Where-Object { $_.Size -gt ($MinimumSizeMB * 1MB) }
                    foreach ($item in $items) {
                        $largeFiles += [PSCustomObject]@{
                            FileName = $item.Name
                            SizeMB = [math]::Round($item.Size / 1MB, 2)
                            Owner = $user.DisplayName
                            LastModified = $item.LastModifiedDateTime
                        }
                    }
                }
            }
            catch {
                Write-Warning "Failed to get large files for user $($user.UserPrincipalName): $_"
            }
        }
        return $largeFiles | Sort-Object SizeMB -Descending
    }
    catch {
        Write-Error "Failed to analyze large files: $_"
        return $null
    }
}

# Main execution
try {
    # Connect to Microsoft Graph
    Connect-ToGraph

    # Gather data
    $usageMetrics = Get-OneDriveUsage -Days 30
    $oneDriveAnalysis = Get-OneDriveAnalysis
    $largeFiles = Get-LargeFiles -MinimumSizeMB 100

    # Generate and open report
    $reportPath = New-OneDriveReport -UsageMetrics $usageMetrics -OneDriveAnalysis $oneDriveAnalysis
    Write-Host "Report generated successfully at: $reportPath" -ForegroundColor Green
    
    # Output large files report
    if ($largeFiles) {
        Write-Host "`nLarge Files Report (>100MB):" -ForegroundColor Yellow
        $largeFiles | Format-Table -AutoSize
    }
    
    Invoke-Item $reportPath
}
catch {
    Write-Error "Script execution failed: $_"
}
