# AzureSqlDB-FW-IP-Update
Powershell Script for Azure Sql Database Firewall IP Update - This will automate when using Dynamic IP from internet service provider where the IP change has to be updated each time in Azure Sql DB to access from local System or Application.

## To use the script:

- Update the configuration variables at the top
- Run the script: .\AzureSqlDB-Ip-Update.ps1
- Authenticate with Azure when prompted (if not already logged in)

## Comman Issues:
- When working on multi tenant/subscription you may encounter issues login to Azure from powershell you can clear the sessions before executing the script.

    `PS> Clear-AzContext -Force`

- When you have both powershell modules AzureRM and Azure you may have reference errors, you may need to uninstall AzureRM
    
    `PS> Uninstall-Module -Name AzureRM -AllVersions -Force`

- When the powershell script if denied by execution policy, you can run the following to bypass for the current scope only
     `PS> Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process`

## How it works:

#### 1. Configuration Variables - At the top of the script, you need to update:
- $ResourceGroupName - Your Azure resource group
- $ServerName - Your Azure SQL Server name
- $FirewallRuleName - Name for the firewall rule (default: "MyExternalIP")
- $SubscriptionId - Azure SubscriptionId
- $TenantId - Azure TenandId

#### 2. Module Management - Automatically checks for and installs:

- Az.Accounts - For Azure authentication
- Az.Sql - For SQL Database management
- Installs in CurrentUser scope if missing

#### 3. External IP Retrieval - Fetches your public IP from ipconfig.me/ip
#### 4. Azure Connection - Connects to Azure (uses existing session if available)
#### 5. Firewall Rule Update - Creates or updates the firewall rule with your current IP
#### 6. User Notification - Displays a detailed summary with your external IP address

The script includes error handling at each step and provides clear, color-coded feedback throughout the process!

Happy Coding!!!