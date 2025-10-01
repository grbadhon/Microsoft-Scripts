# Script to share a user's calendar with another user in Office 365
# Requirements: Exchange Online PowerShell V2 module should be installed

# Function to get valid input
function Get-UserInput {
    param (
        [string]$prompt,
        [string]$validationPattern = ".*",
        [string]$errorMessage = "Invalid input. Please try again."
    )
    do {
        $input = Read-Host -Prompt $prompt
        if ($input -match $validationPattern) {
            return $input
        }
        Write-Host $errorMessage -ForegroundColor Red
    } while ($true)
}

# Function to get calendar permission level
function Get-CalendarPermissionLevel {
    Write-Host "`nAvailable Calendar Permission Levels:" -ForegroundColor Cyan
    Write-Host "1. Reviewer (can view only)"
    Write-Host "2. Editor (can view and edit)"
    Write-Host "3. AvailabilityOnly (can see availability only)"
    Write-Host "4. LimitedDetails (can see availability and subject/location)"
    Write-Host "5. Owner (full control)`n"

    do {
        $choice = Read-Host "Enter the number for desired permission level (1-5)"
        switch ($choice) {
            "1" { return "Reviewer" }
            "2" { return "Editor" }
            "3" { return "AvailabilityOnly" }
            "4" { return "LimitedDetails" }
            "5" { return "Owner" }
            default { 
                Write-Host "Invalid choice. Please enter a number between 1 and 5" -ForegroundColor Red
                continue 
            }
        }
    } while ($true)
}

try {
    # Get user input
    Write-Host "Please provide the following information:" -ForegroundColor Cyan
    $SourceUser = Get-UserInput -prompt "Enter the email of the user whose calendar you want to share" -validationPattern "^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$" -errorMessage "Please enter a valid email address"
    $TargetUser = Get-UserInput -prompt "Enter the email of the user to share the calendar with" -validationPattern "^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$" -errorMessage "Please enter a valid email address"
    
    # Get permission level
    $AccessLevel = Get-CalendarPermissionLevel

    # Check if Exchange Online PowerShell module is installed
    if (!(Get-Module -ListAvailable -Name ExchangeOnlineManagement)) {
        Write-Host "Exchange Online PowerShell module is not installed. Installing now..."
        Install-Module -Name ExchangeOnlineManagement -Force -AllowClobber
    }

    # Import the Exchange Online PowerShell module
    Import-Module ExchangeOnlineManagement

    # Connect to Exchange Online
    Write-Host "Connecting to Exchange Online. Please enter your admin credentials..."
    Connect-ExchangeOnline

    # Get the source user's calendar folder
    $Calendar = $SourceUser + ":\Calendar"

    # Add calendar permission
    Add-MailboxFolderPermission -Identity $Calendar -User $TargetUser -AccessRights $AccessLevel -ErrorAction Stop

    # Verify the permission was added
    $permission = Get-MailboxFolderPermission -Identity $Calendar -User $TargetUser
    if ($permission) {
        Write-Host "`nCalendar sharing configured successfully!" -ForegroundColor Green
        Write-Host "Details:"
        Write-Host "Source Calendar: $SourceUser"
        Write-Host "Shared With: $TargetUser"
        Write-Host "Permission Level: $($permission.AccessRights)"
    }
}
catch {
    if ($_.Exception.Message -like "*already exists*") {
        Write-Host "`nPermission already exists. Updating permission level..." -ForegroundColor Yellow
        Set-MailboxFolderPermission -Identity $Calendar -User $TargetUser -AccessRights $AccessLevel
        Write-Host "Permission updated successfully!" -ForegroundColor Green
    }
    else {
        Write-Host "An error occurred: $($_.Exception.Message)" -ForegroundColor Red
    }
}
finally {
    # Disconnect from Exchange Online
    Disconnect-ExchangeOnline -Confirm:$false
    Write-Host "`nDisconnected from Exchange Online"
    
    # Keep window open
    Read-Host -Prompt "Press Enter to exit"
}
