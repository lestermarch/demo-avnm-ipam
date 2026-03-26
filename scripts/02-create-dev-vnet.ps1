# ============================================================================
# Section 3a -- Create a VNet in the Dev IPAM pool (auto-allocated CIDR)
# ============================================================================
# The VNet address space is automatically assigned from the Dev pool.
# No manual CIDR entry is needed.
#
# Usage:  .\scripts\02-create-dev-vnet.ps1
# ============================================================================

$ErrorActionPreference = 'Stop'

. "$PSScriptRoot\00-resolve-env.ps1"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " Creating VNet in Dev IPAM pool" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan
Write-Host "Pool: $DevPoolId" -ForegroundColor Gray
Write-Host ""

az deployment group create `
    --resource-group $ResourceGroup `
    --template-file "$PSScriptRoot\..\infra\modules\ipam-vnet.bicep" `
    --parameters vnetName='vnet-dev-001' ipamPoolId=$DevPoolId `
    --output table

Write-Host "`n[OK] vnet-dev-001 created with auto-allocated address space." -ForegroundColor Green
Write-Host ""
Write-Host "Portal checklist:" -ForegroundColor Yellow
Write-Host "  1. Open vnet-dev-001 in the portal"
Write-Host "  2. Check Address space -- the CIDR was auto-assigned from the Dev pool"
Write-Host "  3. Note: no manual CIDR entry was required"
Write-Host ""
