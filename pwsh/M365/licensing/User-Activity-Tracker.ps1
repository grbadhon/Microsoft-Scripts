# User-Activity-Tracker.ps1
# This script analyzes user activity patterns and productivity metrics

# Required modules
#Requires -Modules Microsoft.Graph.Authentication
#Requires -Modules Microsoft.Graph.Reports
#Requires -Modules Microsoft.Graph.Users
#Requires -Modules Microsoft.Graph.Identity.SignIns

# Function to connect to Microsoft Graph with required permissions
function Connect-ToGraph {
    $requiredScopes = @(
        "Reports.Read.All",
        "User.Read.All",
        "AuditLog.Read.All",
        "Directory.Read.All"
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

# Function to get user activity data
function Get-UserActivityAnalysis {
    try {
        # Get all users
        $users = Get-MgUser -All
        
        $activityAnalysis = @()
        
        foreach ($user in $users) {
            # Get sign-in activity
            $signIns = Get-MgAuditLogSignIn -Filter "userId eq '$($user.Id)'" -Top 100
            
            # Get Teams activity
            $teamsActivity = Get-MgReportTeamsUserActivityUserDetail -Period "D30" |
                Where-Object { $_.UserPrincipalName -eq $user.UserPrincipalName }
            
            # Get email activity
            $emailActivity = Get-MgReportMailboxUsageDetail -Period "D30" |
                Where-Object { $_.UserPrincipalName -eq $user.UserPrincipalName }
            
            # Calculate activity metrics
            $lastSignIn = if ($signIns) { ($signIns | Sort-Object CreatedDateTime -Descending)[0].CreatedDateTime } else { $null }
            $signInLocations = $signIns | Select-Object -ExpandProperty Location -Unique
            $deviceTypes = $signIns | Select-Object -ExpandProperty DeviceDetail -Unique
            
            $activityStats = @{
                UserPrincipalName = $user.UserPrincipalName
                DisplayName = $user.DisplayName
                Department = $user.Department
                JobTitle = $user.JobTitle
                LastSignIn = $lastSignIn
                SignInCount = $signIns.Count
                UniqueLocations = $signInLocations.Count
                DeviceCount = $deviceTypes.Count
                TeamsMessages = [int]($teamsActivity.TeamChatMessageCount)
                TeamsMeetings = [int]($teamsActivity.MeetingCount)
                EmailsSent = [int]($emailActivity.SendCount)
                EmailsReceived = [int]($emailActivity.ReceiveCount)
                StorageUsed = [long]($emailActivity.StorageUsedInBytes)
                AccountEnabled = $user.AccountEnabled
                RiskLevel = Get-UserRiskLevel $signIns
            }
            
            $activityAnalysis += $activityStats
        }
        
        return $activityAnalysis
    }
    catch {
        Write-Error "Failed to analyze user activity: $_"
        return $null
    }
}

# Helper function to calculate user risk level
function Get-UserRiskLevel {
    param ($SignIns)
    
    $riskScore = 0
    
    if (-not $SignIns) { return "High" }
    
    # Check for suspicious patterns
    $uniqueIPs = $SignIns | Select-Object -ExpandProperty IpAddress -Unique
    $uniqueLocations = $SignIns | Select-Object -ExpandProperty Location -Unique
    $failedAttempts = ($SignIns | Where-Object { $_.Status.ErrorCode -ne 0 }).Count
    
    if ($uniqueIPs.Count -gt 10) { $riskScore += 2 }
    if ($uniqueLocations.Count -gt 5) { $riskScore += 2 }
    if ($failedAttempts -gt 5) { $riskScore += 3 }
    
    switch ($riskScore) {
        { $_ -gt 5 } { return "High" }
        { $_ -gt 2 } { return "Medium" }
        default { return "Low" }
    }
}

# Function to generate HTML report
function Generate-HTMLReport {
    param (
        $ActivityData
    )

    $reportDate = Get-Date -Format "yyyy-MM-dd HH:mm"
    $computerName = $env:COMPUTERNAME
    $reportPath = "$env:USERPROFILE\Desktop\UserActivityReport_${computerName}_${reportDate}.html"

    $htmlHeader = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Activity Analysis</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .gradient-header {
            background: linear-gradient(45deg, #FF416C, #FF4B2B);
            color: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
        }
        .card {
            margin-bottom: 20px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }
        .risk-high { color: #dc3545; font-weight: bold; }
        .risk-medium { color: #ffc107; }
        .risk-low { color: #28a745; }
        .activity-high { background-color: #d1e7dd; }
        .activity-medium { background-color: #fff3cd; }
        .activity-low { background-color: #f8d7da; }
    </style>
</head>
<body class="container-fluid p-4">
"@

    # Calculate statistics
    $totalUsers = $ActivityData.Count
    $activeUsers = ($ActivityData | Where-Object { $_.LastSignIn -gt (Get-Date).AddDays(-30) }).Count
    $inactiveUsers = $totalUsers - $activeUsers
    $highRiskUsers = ($ActivityData | Where-Object { $_.RiskLevel -eq "High" }).Count
    $totalTeamsMessages = ($ActivityData | Measure-Object -Property TeamsMessages -Sum).Sum
    $totalEmails = ($ActivityData | Measure-Object -Property EmailsSent -Sum).Sum

    $htmlBody = @"
    <div class="gradient-header">
        <h1>User Activity Analysis</h1>
        <p>Generated on $reportDate for $computerName</p>
    </div>

    <div class="row">
        <div class="col-md-6">
            <div class="card">
                <div class="card-body">
                    <h5 class="card-title">Activity Overview</h5>
                    <canvas id="activityChart"></canvas>
                </div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="card">
                <div class="card-body">
                    <h5 class="card-title">Activity Statistics</h5>
                    <table class="table table-striped">
                        <tr><td>Total Users</td><td>$totalUsers</td></tr>
                        <tr><td>Active Users (30 days)</td><td class="risk-low">$activeUsers</td></tr>
                        <tr><td>Inactive Users</td><td class="risk-high">$inactiveUsers</td></tr>
                        <tr><td>High Risk Users</td><td class="risk-high">$highRiskUsers</td></tr>
                        <tr><td>Total Teams Messages</td><td>$totalTeamsMessages</td></tr>
                        <tr><td>Total Emails</td><td>$totalEmails</td></tr>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <div class="card mt-4">
        <div class="card-body">
            <h5 class="card-title">Detailed User Activity</h5>
            <div class="table-responsive">
                <table class="table table-striped">
                    <thead>
                        <tr>
                            <th>User</th>
                            <th>Department</th>
                            <th>Last Activity</th>
                            <th>Teams Activity</th>
                            <th>Email Activity</th>
                            <th>Sign-ins</th>
                            <th>Risk Level</th>
                        </tr>
                    </thead>
                    <tbody>
"@

    foreach ($user in ($ActivityData | Sort-Object LastSignIn -Descending)) {
        $riskClass = switch ($user.RiskLevel) {
            "High" { "risk-high" }
            "Medium" { "risk-medium" }
            "Low" { "risk-low" }
        }
        
        $activityLevel = $user.TeamsMessages + $user.EmailsSent
        $activityClass = if ($activityLevel -gt 100) {
            "activity-high"
        } elseif ($activityLevel -gt 50) {
            "activity-medium"
        } else {
            "activity-low"
        }
        
        $htmlBody += @"
                        <tr class="$activityClass">
                            <td>$($user.DisplayName)</td>
                            <td>$($user.Department)</td>
                            <td>$($user.LastSignIn)</td>
                            <td>$($user.TeamsMessages) messages<br>$($user.TeamsMeetings) meetings</td>
                            <td>$($user.EmailsSent) sent<br>$($user.EmailsReceived) received</td>
                            <td>$($user.SignInCount) from $($user.UniqueLocations) locations</td>
                            <td class="$riskClass">$($user.RiskLevel)</td>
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
        const ctx = document.getElementById('activityChart').getContext('2d');
        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: ['Active Users', 'Inactive Users', 'High Risk'],
                datasets: [{
                    data: [$activeUsers, $inactiveUsers, $highRiskUsers],
                    backgroundColor: ['#28a745', '#dc3545', '#ffc107']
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

    Write-Host "Analyzing user activity..."
    $activityAnalysis = Get-UserActivityAnalysis

    if ($activityAnalysis) {
        Write-Host "Generating HTML report..."
        $reportPath = Generate-HTMLReport -ActivityData $activityAnalysis
        
        Write-Host "Opening report in Chrome..."
        Start-Process "chrome.exe" -ArgumentList $reportPath
        
        Write-Host "Report generated successfully at: $reportPath" -ForegroundColor Green
    }
}
catch {
    Write-Error "Script execution failed: $_"
}
