# ============================================================
# Azure Database Firewall IP Update Script
# ============================================================
# This script updates Azure SQL Database firewall rules with your current external IP
# ============================================================

# Configuration Variables - UPDATE THESE VALUES
$ResourceGroupName = ""                     # Resource Group Name
$ServerName = ""                	        # ServerName only not FQDN
$FirewallRuleName = "MyCurrentExternalIP"   # Your Firewall RuleName
$SubscriptionId = ""                        # Subscription Id  
$TenantId = ""                              # TenantId
# ============================================================
# Script Logic - No changes needed below this line
# ============================================================

# Required PowerShell modules
$RequiredModules = @("Az.Accounts", "Az.Sql")

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "Azure Database Firewall IP Update Script" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Function to check and install required modules
function Install-RequiredModule {
    param (
        [string]$ModuleName
    )
    
    Write-Host "Checking for module: $ModuleName..." -ForegroundColor Yellow
    
    if (Get-Module -ListAvailable -Name $ModuleName) {
        Write-Host "Module $ModuleName is already installed." -ForegroundColor Green
        Import-Module $ModuleName -ErrorAction Stop
    } else {
        Write-Host "Module $ModuleName not found. Installing..." -ForegroundColor Yellow
        try {
            Install-Module -Name $ModuleName -Scope CurrentUser -Force -AllowClobber -ErrorAction Stop
            Write-Host "Module $ModuleName installed successfully." -ForegroundColor Green
            Import-Module $ModuleName -ErrorAction Stop
        } catch {
            Write-Host "Failed to install module $ModuleName. Error: $_" -ForegroundColor Red
            exit 1
        }
    }
}
# Check and install required modules
Write-Host "Step 1: Checking required PowerShell modules..." -ForegroundColor Cyan
Write-Host ""

foreach ($module in $RequiredModules) {
    Install-RequiredModule -ModuleName $module
}

Write-Host ""

# Get external IP address
Write-Host "Step 2: Retrieving your external IP address..." -ForegroundColor Cyan
try {
    $ExternalIP = (Invoke-WebRequest -Uri "http://ifconfig.me/ip" -UseBasicParsing).Content.Trim()
    Write-Host "External IP retrieved: $ExternalIP" -ForegroundColor Green
} catch {
    Write-Host "Failed to retrieve external IP address. Error: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Connect to Azure
Write-Host "Step 3: Connecting to Azure..." -ForegroundColor Cyan
try {
    $AzContext = Get-AzContext
    if (-not $AzContext) {
        Write-Host "  No active Azure session found. Initiating login..." -ForegroundColor Yellow
        Connect-AzAccount -TenantId "$TenantId" -SubscriptionId "$SubscriptionId" -ErrorAction Stop | Out-Null
        Write-Host "Successfully connected to Azure." -ForegroundColor Green
    } else {
        Write-Host "Using existing Azure session: $($AzContext.Account.Id)" -ForegroundColor Green
    }
    
    # Set subscription if specified
    if ($SubscriptionId) {
        Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
        Write-Host "Subscription set to: $SubscriptionId" -ForegroundColor Green
    }
} catch {
    Write-Host "Failed to connect to Azure. Error: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Update firewall rule
Write-Host "Step 4: Updating Azure SQL Database firewall rule..." -ForegroundColor Cyan
try {
    # Check if firewall rule exists
    $ExistingRule = Get-AzSqlServerFirewallRule -ResourceGroupName $ResourceGroupName `
                                                 -ServerName $ServerName `
                                                 -FirewallRuleName $FirewallRuleName `
                                                 -ErrorAction SilentlyContinue
    
    if ($ExistingRule) {
        Write-Host "  Firewall rule '$FirewallRuleName' exists. Updating..." -ForegroundColor Yellow
        Set-AzSqlServerFirewallRule -ResourceGroupName $ResourceGroupName `
                                     -ServerName $ServerName `
                                     -FirewallRuleName $FirewallRuleName `
                                     -StartIpAddress $ExternalIP `
                                     -EndIpAddress $ExternalIP | Out-Null
        Write-Host "Firewall rule updated successfully." -ForegroundColor Green
    } else {
        Write-Host "  Firewall rule '$FirewallRuleName' does not exist. Creating..." -ForegroundColor Yellow
        New-AzSqlServerFirewallRule -ResourceGroupName $ResourceGroupName `
                                     -ServerName $ServerName `
                                     -FirewallRuleName $FirewallRuleName `
                                     -StartIpAddress $ExternalIP `
                                     -EndIpAddress $ExternalIP | Out-Null
        Write-Host " Firewall rule created successfully." -ForegroundColor Green
    }
} catch {
    Write-Host " Failed to update firewall rule. Error: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "SUCCESS!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "External IP Address Added: $ExternalIP" -ForegroundColor Green
Write-Host "Firewall Rule Name: $FirewallRuleName" -ForegroundColor Green
Write-Host "SQL Server: $ServerName" -ForegroundColor Green
Write-Host "Resource Group: $ResourceGroupName" -ForegroundColor Green
Write-Host ""
Write-Host "You can now connect to your Azure SQL Database from SQL Server Management Studio." -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan