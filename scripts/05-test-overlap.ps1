# ============================================================================
# Section 5 -- Demonstrate overlap prevention
# ============================================================================
# Attempts to create a VNet with a manually specified CIDR that overlaps an
# existing allocation.  The deployment SHOULD fail with a conflict error,
# proving that AVNM blocks overlapping address space at the platform level.
#
# Usage:  .\scripts\05-test-overlap.ps1
# ============================================================================

$ErrorActionPreference = 'Continue'

. "$PSScriptRoot\00-resolve-env.ps1"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " Testing overlap prevention" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan
Write-Host "Attempting to create a VNet with a manually specified CIDR" -ForegroundColor Yellow
Write-Host "that overlaps the Dev pool allocation (10.10.0.0/24)..." -ForegroundColor Yellow
Write-Host ""

# Attempt to create a VNet with an explicit CIDR that overlaps the Dev pool
az deployment group create `
    --resource-group $ResourceGroup `
    --template-file "$PSScriptRoot\..\infra\overlap-test.bicep" `
    --parameters ipamPoolId=$DevPoolId `
    --output table

Write-Host ""
if ($LASTEXITCODE -ne 0) {
    Write-Host "[EXPECTED] Deployment failed -- AVNM blocked the overlapping CIDR." -ForegroundColor Green
    Write-Host ""
    Write-Host "Key message:" -ForegroundColor Yellow
    Write-Host "  Without IPAM, this failure only shows up at deployment time -- hours later."
    Write-Host "  With IPAM, the conflict is caught BEFORE any resource is deployed."
} else {
    Write-Host "[WARNING] Deployment succeeded unexpectedly. Check the template." -ForegroundColor Red
}
Write-Host ""
