# Azure Resource Management Script
# This script provides functions for managing Azure resources
# Requires Az PowerShell module

# Function to ensure required modules are installed
function Initialize-AzureEnvironment {
    if (!(Get-Module -ListAvailable -Name Az)) {
        Write-Host "Az module not found. Installing..." -ForegroundColor Yellow
        Install-Module -Name Az -Force -AllowClobber -Scope CurrentUser
    }
}

# Function to get Azure resources
function Get-AzureResourceReport {
    param (
        [Parameter(Mandatory=$false)]
        [string]$SubscriptionId,
        [Parameter(Mandatory=$false)]
        [string]$ResourceGroupName,
        [Parameter(Mandatory=$false)]
        [string]$ReportPath = "$env:USERPROFILE\Desktop\AzureResourceReport.html"
    )

    try {
        # Connect to Azure if not already connected
        $context = Get-AzContext
        if (!$context) {
            Connect-AzAccount
        }

        # Set subscription if provided
        if ($SubscriptionId) {
            Set-AzContext -SubscriptionId $SubscriptionId
        }

        $report = @{
            Timestamp = Get-Date
            Subscription = (Get-AzContext).Subscription
            ResourceGroups = @()
            VirtualMachines = @()
            StorageAccounts = @()
            WebApps = @()
            SqlDatabases = @()
            NetworkInterfaces = @()
        }

        # Get Resource Groups
        Write-Host "Getting Resource Groups..." -ForegroundColor Cyan
        if ($ResourceGroupName) {
            $resourceGroups = Get-AzResourceGroup -Name $ResourceGroupName
        }
        else {
            $resourceGroups = Get-AzResourceGroup
        }

        foreach ($rg in $resourceGroups) {
            $report.ResourceGroups += @{
                Name = $rg.ResourceGroupName
                Location = $rg.Location
                Tags = $rg.Tags
            }

            # Get VMs
            Write-Host "Getting Virtual Machines in $($rg.ResourceGroupName)..." -ForegroundColor Cyan
            $vms = Get-AzVM -ResourceGroupName $rg.ResourceGroupName
            foreach ($vm in $vms) {
                $report.VirtualMachines += @{
                    Name = $vm.Name
                    ResourceGroup = $rg.ResourceGroupName
                    Location = $vm.Location
                    Size = $vm.HardwareProfile.VmSize
                    OS = $vm.StorageProfile.OsDisk.OsType
                    Status = (Get-AzVM -ResourceGroupName $rg.ResourceGroupName -Name $vm.Name -Status).Statuses[1].DisplayStatus
                }
            }

            # Get Storage Accounts
            Write-Host "Getting Storage Accounts in $($rg.ResourceGroupName)..." -ForegroundColor Cyan
            $storageAccounts = Get-AzStorageAccount -ResourceGroupName $rg.ResourceGroupName
            foreach ($sa in $storageAccounts) {
                $report.StorageAccounts += @{
                    Name = $sa.StorageAccountName
                    ResourceGroup = $rg.ResourceGroupName
                    Location = $sa.Location
                    SkuName = $sa.Sku.Name
                    Kind = $sa.Kind
                }
            }

            # Get Web Apps
            Write-Host "Getting Web Apps in $($rg.ResourceGroupName)..." -ForegroundColor Cyan
            $webApps = Get-AzWebApp -ResourceGroupName $rg.ResourceGroupName
            foreach ($wa in $webApps) {
                $report.WebApps += @{
                    Name = $wa.Name
                    ResourceGroup = $rg.ResourceGroupName
                    Location = $wa.Location
                    State = $wa.State
                    Url = "https://$($wa.DefaultHostName)"
                }
            }

            # Get SQL Databases
            Write-Host "Getting SQL Databases in $($rg.ResourceGroupName)..." -ForegroundColor Cyan
            $sqlServers = Get-AzSqlServer -ResourceGroupName $rg.ResourceGroupName
            foreach ($server in $sqlServers) {
                $databases = Get-AzSqlDatabase -ResourceGroupName $rg.ResourceGroupName -ServerName $server.ServerName
                foreach ($db in $databases) {
                    if ($db.DatabaseName -ne "master") {
                        $report.SqlDatabases += @{
                            Name = $db.DatabaseName
                            Server = $server.ServerName
                            ResourceGroup = $rg.ResourceGroupName
                            Location = $db.Location
                            Edition = $db.Edition
                            Status = $db.Status
                        }
                    }
                }
            }

            # Get Network Interfaces
            Write-Host "Getting Network Interfaces in $($rg.ResourceGroupName)..." -ForegroundColor Cyan
            $nics = Get-AzNetworkInterface -ResourceGroupName $rg.ResourceGroupName
            foreach ($nic in $nics) {
                $report.NetworkInterfaces += @{
                    Name = $nic.Name
                    ResourceGroup = $rg.ResourceGroupName
                    Location = $nic.Location
                    PrivateIP = $nic.IpConfigurations[0].PrivateIpAddress
                    PublicIP = if ($nic.IpConfigurations[0].PublicIpAddress) { 
                        (Get-AzPublicIpAddress -ResourceGroupName $rg.ResourceGroupName -Name $nic.IpConfigurations[0].PublicIpAddress.Id.Split('/')[-1]).IpAddress 
                    } else { "None" }
                }
            }
        }

        # Generate HTML Report
        $htmlReport = @"
        <html>
        <head>
            <title>Azure Resource Report</title>
            <style>
                body { font-family: Arial, sans-serif; margin: 20px; }
                table { border-collapse: collapse; width: 100%; margin-bottom: 20px; }
                th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
                th { background-color: #0078D4; color: white; }
                tr:nth-child(even) { background-color: #f2f2f2; }
                h2 { color: #0078D4; }
            </style>
        </head>
        <body>
            <h1>Azure Resource Report</h1>
            <p>Generated on: $($report.Timestamp)</p>
            <p>Subscription: $($report.Subscription.Name) ($($report.Subscription.Id))</p>

            <h2>Resource Groups</h2>
            <table>
                <tr>
                    <th>Name</th>
                    <th>Location</th>
                    <th>Tags</th>
                </tr>
"@

        foreach ($rg in $report.ResourceGroups) {
            $htmlReport += @"
                <tr>
                    <td>$($rg.Name)</td>
                    <td>$($rg.Location)</td>
                    <td>$($rg.Tags | ConvertTo-Json)</td>
                </tr>
"@
        }

        $htmlReport += @"
            </table>

            <h2>Virtual Machines</h2>
            <table>
                <tr>
                    <th>Name</th>
                    <th>Resource Group</th>
                    <th>Location</th>
                    <th>Size</th>
                    <th>OS</th>
                    <th>Status</th>
                </tr>
"@

        foreach ($vm in $report.VirtualMachines) {
            $htmlReport += @"
                <tr>
                    <td>$($vm.Name)</td>
                    <td>$($vm.ResourceGroup)</td>
                    <td>$($vm.Location)</td>
                    <td>$($vm.Size)</td>
                    <td>$($vm.OS)</td>
                    <td>$($vm.Status)</td>
                </tr>
"@
        }

        $htmlReport += @"
            </table>

            <h2>Storage Accounts</h2>
            <table>
                <tr>
                    <th>Name</th>
                    <th>Resource Group</th>
                    <th>Location</th>
                    <th>SKU</th>
                    <th>Kind</th>
                </tr>
"@

        foreach ($sa in $report.StorageAccounts) {
            $htmlReport += @"
                <tr>
                    <td>$($sa.Name)</td>
                    <td>$($sa.ResourceGroup)</td>
                    <td>$($sa.Location)</td>
                    <td>$($sa.SkuName)</td>
                    <td>$($sa.Kind)</td>
                </tr>
"@
        }

        $htmlReport += @"
            </table>

            <h2>Web Apps</h2>
            <table>
                <tr>
                    <th>Name</th>
                    <th>Resource Group</th>
                    <th>Location</th>
                    <th>State</th>
                    <th>URL</th>
                </tr>
"@

        foreach ($wa in $report.WebApps) {
            $htmlReport += @"
                <tr>
                    <td>$($wa.Name)</td>
                    <td>$($wa.ResourceGroup)</td>
                    <td>$($wa.Location)</td>
                    <td>$($wa.State)</td>
                    <td><a href="$($wa.Url)" target="_blank">$($wa.Url)</a></td>
                </tr>
"@
        }

        $htmlReport += @"
            </table>

            <h2>SQL Databases</h2>
            <table>
                <tr>
                    <th>Name</th>
                    <th>Server</th>
                    <th>Resource Group</th>
                    <th>Location</th>
                    <th>Edition</th>
                    <th>Status</th>
                </tr>
"@

        foreach ($db in $report.SqlDatabases) {
            $htmlReport += @"
                <tr>
                    <td>$($db.Name)</td>
                    <td>$($db.Server)</td>
                    <td>$($db.ResourceGroup)</td>
                    <td>$($db.Location)</td>
                    <td>$($db.Edition)</td>
                    <td>$($db.Status)</td>
                </tr>
"@
        }

        $htmlReport += @"
            </table>

            <h2>Network Interfaces</h2>
            <table>
                <tr>
                    <th>Name</th>
                    <th>Resource Group</th>
                    <th>Location</th>
                    <th>Private IP</th>
                    <th>Public IP</th>
                </tr>
"@

        foreach ($nic in $report.NetworkInterfaces) {
            $htmlReport += @"
                <tr>
                    <td>$($nic.Name)</td>
                    <td>$($nic.ResourceGroup)</td>
                    <td>$($nic.Location)</td>
                    <td>$($nic.PrivateIP)</td>
                    <td>$($nic.PublicIP)</td>
                </tr>
"@
        }

        $htmlReport += @"
            </table>
        </body>
        </html>
"@

        # Save report
        $htmlReport | Out-File -FilePath $ReportPath -Force
        Write-Host "`nAzure resource report generated at: $ReportPath" -ForegroundColor Green

    }
    catch {
        Write-Host "An error occurred: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Main script
try {
    # Initialize Azure environment
    Initialize-AzureEnvironment

    # Show menu
    Write-Host "`n=== Azure Resource Management ===" -ForegroundColor Cyan
    Write-Host "1. Generate full resource report"
    Write-Host "2. Generate report for specific subscription"
    Write-Host "3. Generate report for specific resource group"
    Write-Host "Q. Quit"

    $choice = Read-Host "`nEnter your choice"

    switch ($choice) {
        "1" {
            Get-AzureResourceReport
        }
        "2" {
            $subId = Read-Host "Enter Subscription ID"
            Get-AzureResourceReport -SubscriptionId $subId
        }
        "3" {
            $rgName = Read-Host "Enter Resource Group name"
            Get-AzureResourceReport -ResourceGroupName $rgName
        }
        "Q" {
            return
        }
        default {
            Write-Host "Invalid choice" -ForegroundColor Red
        }
    }
}
catch {
    Write-Host "An error occurred: $($_.Exception.Message)" -ForegroundColor Red
}

# Keep window open
Read-Host -Prompt "Press Enter to exit"
