#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Identity.DirectoryManagement

<#
.SYNOPSIS
    Generates a report of privileged role assignments and activities in Entra ID.
.DESCRIPTION
    This script analyzes privileged role assignments, permanent vs eligible assignments,
    and generates an HTML report with visualizations of role distribution and recommendations.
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
            "Directory.Read.All",
            "RoleManagement.Read.Directory",
            "User.Read.All"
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

# Function to get directory roles
function Get-DirectoryRoles {
    try {
        $roles = Get-MgDirectoryRole -ExpandProperty Members
        return $roles
    }
    catch {
        Write-Error "Failed to retrieve directory roles: $_"
        return $null
    }
}

# Function to analyze role assignments
function Analyze-RoleAssignments {
    param (
        [Parameter(Mandatory = $true)]
        $Roles
    )

    $analysis = @{
        TotalRoles = $Roles.Count
        RolesWithMembers = 0
        TotalAssignments = 0
        RoleDistribution = @{}
        HighPrivilegeRoles = @()
        Recommendations = @()
    }

    # Define high-privilege roles
    $highPrivilegeRoleNames = @(
        "Global Administrator",
        "Privileged Role Administrator",
        "Security Administrator",
        "Exchange Administrator",
        "SharePoint Administrator",
        "Password Administrator"
    )

    foreach ($role in $Roles) {
        $memberCount = $role.Members.Count
        if ($memberCount -gt 0) {
            $analysis.RolesWithMembers++
            $analysis.TotalAssignments += $memberCount
            $analysis.RoleDistribution[$role.DisplayName] = $memberCount

            # Check for high-privilege roles
            if ($highPrivilegeRoleNames -contains $role.DisplayName) {
                $analysis.HighPrivilegeRoles += @{
                    RoleName = $role.DisplayName
                    MemberCount = $memberCount
                }

                # Add recommendations based on member count
                if ($memberCount -gt 5 -and $role.DisplayName -eq "Global Administrator") {
                    $analysis.Recommendations += "High number of Global Administrators ($memberCount) detected. Consider reducing to improve security."
                }
            }
        }
    }

    # Add general recommendations
    if ($analysis.HighPrivilegeRoles.Count -gt 0) {
        $analysis.Recommendations += "Review high-privilege role assignments regularly"
        $analysis.Recommendations += "Implement Privileged Identity Management (PIM) for just-in-time access"
    }

    return $analysis
}

# Function to generate HTML report with charts
function Generate-HTMLReport {
    param (
        [Parameter(Mandatory = $true)]
        $Analysis
    )

    $reportPath = Join-Path $PSScriptRoot "PrivilegedRoleReport.html"
    $reportDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    # Prepare chart data
    $roleLabels = "'$(($Analysis.RoleDistribution.Keys -join "','"))'"
    $roleData = "[$($Analysis.RoleDistribution.Values -join ',')]"

    $html = @"
<!DOCTYPE html>
<html>
<head>
    <title>Privileged Role Analysis Report</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
    <div class="container mt-4">
        <h1>Privileged Role Analysis Report</h1>
        <p class="text-muted">Report generated on $reportDate</p>

        <div class="row">
            <div class="col-12">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Role Assignment Distribution</h5>
                        <canvas id="roleChart"></canvas>
                    </div>
                </div>
            </div>
        </div>

        <div class="row mt-4">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Summary</h5>
                        <ul>
                            <li>Total Roles: $($Analysis.TotalRoles)</li>
                            <li>Roles with Members: $($Analysis.RolesWithMembers)</li>
                            <li>Total Assignments: $($Analysis.TotalAssignments)</li>
                        </ul>
                    </div>
                </div>
            </div>
            <div class="col-md-6">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">High-Privilege Roles</h5>
                        <ul>
"@

    foreach ($role in $Analysis.HighPrivilegeRoles) {
        $html += @"
                            <li>$($role.RoleName): $($role.MemberCount) members</li>
"@
    }

    $html += @"
                        </ul>
                    </div>
                </div>
            </div>
        </div>

        <div class="row mt-4">
            <div class="col-12">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Recommendations</h5>
                        <ul>
"@

    foreach ($recommendation in $Analysis.Recommendations) {
        $html += @"
                            <li>$recommendation</li>
"@
    }

    $html += @"
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Role Distribution Chart
        new Chart(document.getElementById('roleChart'), {
            type: 'bar',
            data: {
                labels: [$roleLabels],
                datasets: [{
                    label: 'Number of Members',
                    data: $roleData,
                    backgroundColor: '#20c997'
                }]
            },
            options: {
                responsive: true,
                scales: {
                    y: {
                        beginAtZero: true
                    },
                    x: {
                        ticks: {
                            maxRotation: 45,
                            minRotation: 45
                        }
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

    # Get directory roles
    $roles = Get-DirectoryRoles
    if ($null -ne $roles) {
        # Analyze roles and generate report
        $analysis = Analyze-RoleAssignments -Roles $roles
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
