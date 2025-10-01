# Script to create a shared mailbox in Office 365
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

try {
    # Get user input for mailbox details
    Write-Host "Please provide the following information for the shared mailbox:" -ForegroundColor Cyan
    $MailboxName = Get-UserInput -prompt "Enter the mailbox name"
    $EmailAddress = Get-UserInput -prompt "Enter the email address" -validationPattern "^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$" -errorMessage "Please enter a valid email address"
    $DisplayName = Get-UserInput -prompt "Enter the display name (press Enter to use mailbox name)"

    # If display name is empty, use mailbox name
    if ([string]::IsNullOrWhiteSpace($DisplayName)) {
        $DisplayName = $MailboxName
    }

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

    # Create the shared mailbox
    Write-Host "Creating shared mailbox: $MailboxName"
    New-Mailbox -Shared -Name $MailboxName -DisplayName $DisplayName -PrimarySmtpAddress $EmailAddress

    # Wait for mailbox creation to complete
    Start-Sleep -Seconds 10

    # Verify the mailbox was created
    $newMailbox = Get-Mailbox -Identity $MailboxName
    if ($newMailbox) {
        Write-Host "Shared mailbox created successfully!" -ForegroundColor Green
        Write-Host "Mailbox details:"
        Write-Host "Name: $($newMailbox.Name)"
        Write-Host "Email: $($newMailbox.PrimarySmtpAddress)"
        Write-Host "Display Name: $($newMailbox.DisplayName)"
    } else {
        Write-Host "Could not verify mailbox creation. Please check Exchange Admin Center." -ForegroundColor Yellow
    }
}
catch {
    Write-Host "An error occurred: $($_.Exception.Message)" -ForegroundColor Red
}
finally {
    # Disconnect from Exchange Online
    Disconnect-ExchangeOnline -Confirm:$false
    Write-Host "Disconnected from Exchange Online"
    
    # Keep window open
    Read-Host -Prompt "Press Enter to exit"
}
