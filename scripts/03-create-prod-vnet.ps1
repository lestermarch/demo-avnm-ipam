# ============================================================================
# Section 3b -- Create a VNet in the Prod IPAM pool (auto-allocated CIDR)
# ============================================================================
# A second VNet is created in the Prod pool to demonstrate that each pool
# allocates from its own range -- zero overlap guaranteed.
#
# Usage:  .\scripts\03-create-prod-vnet.ps1
# ============================================================================

$ErrorActionPreference = 'Stop'

. "$PSScriptRoot\00-resolve-env.ps1"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " Creating VNet in Prod IPAM pool" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan
Write-Host "Pool: $ProdPoolId" -ForegroundColor Gray
Write-Host ""

az deployment group create `
    --resource-group $ResourceGroup `
    --template-file "$PSScriptRoot\..\infra\modules\ipam-vnet.bicep" `
    --parameters vnetName='vnet-prod-001' ipamPoolId=$ProdPoolId `
    --output table

Write-Host "`n[OK] vnet-prod-001 created with auto-allocated address space." -ForegroundColor Green
Write-Host ""
Write-Host "Portal checklist:" -ForegroundColor Yellow
Write-Host "  1. Open vnet-prod-001 -- address space comes from the Prod pool (10.30.x.x)"
Write-Host "  2. Compare with vnet-dev-001 -- different CIDR, zero overlap"
Write-Host "  3. Key message: you never touch a spreadsheet again"
Write-Host ""
