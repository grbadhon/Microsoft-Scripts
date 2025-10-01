# Microsoft Scripts Collection

A comprehensive collection of automation scripts for Microsoft services including Microsoft 365 and Azure.

## Directory Structure

```
Microsoft Scripts/
├── pwsh/                     # PowerShell Scripts
│   ├── Azure/               # Azure-related scripts
│   └── M365/                # Microsoft 365 scripts
│       ├── entra id/        # Identity and access management
│       ├── exchange/        # Exchange Online management
│       ├── licensing/       # License management
│       └── onedrive/        # OneDrive management
├── python/                   # Python Scripts
└── docs/                     # Documentation
    ├── CHANGELOG.md         # Version history
    └── TROUBLESHOOTING.md   # Troubleshooting guide
```

## Prerequisites

### PowerShell Scripts
- PowerShell 5.1 or higher
- Microsoft Graph PowerShell SDK
- Azure PowerShell modules (for Azure scripts)
- Microsoft.Graph modules (for M365 scripts)

### Python Scripts
- Python 3.8 or higher
- Required packages listed in requirements.txt

## Quick Start

### For PowerShell Scripts:
1. Install required modules:
```powershell
# For M365 scripts
Install-Module Microsoft.Graph -Force

# For Azure scripts
Install-Module Az -Force
```

2. Connect to the required service:
```powershell
# For M365
Connect-MgGraph -Scopes "Directory.Read.All", "User.Read.All"

# For Azure
Connect-AzAccount
```

3. Navigate to the script directory and run the desired script:
```powershell
cd .\pwsh\M365\entra id\
.\script-name.ps1
```

### For Python Scripts:
1. Install requirements:
```bash
pip install -r requirements.txt
```

2. Run the desired script:
```bash
python script-name.py
```

## Documentation

- See [CHANGELOG.md](docs/CHANGELOG.md) for version history
- See [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) for common issues and solutions
- Each directory contains its own README with specific documentation

## Security Considerations

- All scripts use modern authentication methods
- Support for Multi-Factor Authentication (MFA)
- No credentials are stored in scripts
- Audit logging capabilities

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Support

For issues and feature requests, please check the troubleshooting guide first, then create an issue if needed.
