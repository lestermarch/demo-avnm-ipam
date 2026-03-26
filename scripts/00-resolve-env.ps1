# Resolves AZD environment values into variables for use by demo scripts.
# Dot-source this file:  . .\scripts\00-resolve-env.ps1

$ErrorActionPreference = 'Stop'

$EnvName        = (azd env get-value AZURE_ENV_NAME)
$Location       = (azd env get-value AZURE_LOCATION)
$SubscriptionId = (az account show --query id -o tsv)
$ResourceGroup  = "rg-$EnvName"
$NmName         = "avnm-$EnvName"
$BasePoolPath   = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Network/networkManagers/$NmName/ipamPools"

$DevPoolId  = "$BasePoolPath/ipam-dev"
$TestPoolId = "$BasePoolPath/ipam-test"
$ProdPoolId = "$BasePoolPath/ipam-prod"

Write-Host "Environment : $EnvName"   -ForegroundColor Gray
Write-Host "Location    : $Location"  -ForegroundColor Gray
Write-Host "RG          : $ResourceGroup" -ForegroundColor Gray
Write-Host "AVNM        : $NmName"    -ForegroundColor Gray
