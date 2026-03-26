# ============================================================================
# Cleanup -- Tear down all demo resources
# ============================================================================
#
# Usage:  .\scripts\99-cleanup.ps1
# ============================================================================

$ErrorActionPreference = 'Stop'

Write-Host "`n========================================" -ForegroundColor Red
Write-Host " Cleaning up demo resources" -ForegroundColor Red
Write-Host "========================================`n" -ForegroundColor Red

azd down --force --purge

Write-Host "`n[OK] All demo resources removed." -ForegroundColor Green
Write-Host ""
