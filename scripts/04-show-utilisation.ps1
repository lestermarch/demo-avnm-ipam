# ============================================================================
# Section 4 -- Show IPAM pool utilisation
# ============================================================================
# Queries the AVNM REST API to display pool usage for each child pool.
#
# Usage:  .\scripts\04-show-utilisation.ps1
# ============================================================================

$ErrorActionPreference = 'Stop'

. "$PSScriptRoot\00-resolve-env.ps1"

$apiVersion = '2024-05-01'

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " IPAM Pool Utilisation" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

foreach ($pool in @(
    @{ Name = 'Dev';  Id = $DevPoolId  },
    @{ Name = 'Test'; Id = $TestPoolId },
    @{ Name = 'Prod'; Id = $ProdPoolId }
)) {
    Write-Host "-- $($pool.Name) Pool --" -ForegroundColor Yellow

    $usage = az rest `
        --method POST `
        --url "$($pool.Id)/getPoolUsage?api-version=$apiVersion" `
        | ConvertFrom-Json

    if ($usage) {
        Write-Host ("  Address prefixes     : {0}" -f ($usage.addressPrefixes -join ', '))
        Write-Host ("  Child pool prefixes  : {0}" -f ($usage.childPools -join ', '))
        Write-Host ("  Allocated addresses  : {0}" -f ($usage.allocatedAddressPrefixes -join ', '))
        Write-Host ("  Total number of IPs  : {0}" -f $usage.totalNumberOfIPAddresses)
        Write-Host ("  Allocated IPs        : {0}" -f $usage.allocatedNumberOfIPAddresses)
        Write-Host ("  Available IPs        : {0}" -f $usage.availableNumberOfIPAddresses)
    } else {
        Write-Host "  (no usage data returned)" -ForegroundColor DarkGray
    }
    Write-Host ""
}

Write-Host "Portal checklist:" -ForegroundColor Yellow
Write-Host "  1. Open AVNM > IP address management > IP address pools"
Write-Host "  2. Select any pool to see the Utilisation view"
Write-Host "  3. Highlight: remaining space is calculated automatically"
Write-Host ""
