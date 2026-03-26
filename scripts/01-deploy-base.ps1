# ============================================================================
# Section 2 -- Deploy AVNM instance and IPAM pools (pre-demo setup)
# ============================================================================
# Deploys: Azure Virtual Network Manager, root pool (10.0.0.0/8),
#          and three child pools (Dev /16, Test /16, Prod /16).
#
# Usage:  .\scripts\01-deploy-base.ps1
# ============================================================================

$ErrorActionPreference = 'Stop'

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " Deploying AVNM + IPAM base infra" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

azd provision

Write-Host "`n[OK] Base deployment complete." -ForegroundColor Green
Write-Host ""
Write-Host "Portal checklist:" -ForegroundColor Yellow
Write-Host "  1. Open Azure Virtual Network Manager in the portal"
Write-Host "  2. Navigate to IP address management > IP address pools"
Write-Host "  3. Verify root pool (10.0.0.0/8) and three child pools"
Write-Host ""
