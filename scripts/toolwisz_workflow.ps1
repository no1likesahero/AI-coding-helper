# PowerShell Workflow Script for Toolwisz
# Usage: toolwisz_workflow.ps1
# Description: Complete workflow for Toolwisz repository - copy scripts, test, and fix
#

$ErrorActionPreference = "Stop"

# Configuration
$SourceDir = "."  # Current directory (Downloads)
$DestDir = "C:\Users\no1likesahero\Documents\GitHub\Toolwisz\scripts"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Toolwisz Complete Workflow"
Write-Host "Repository: C:\Users\no1likesahero\Documents\GitHub\Toolwisz"
Write-Host "Scripts Location: $DestDir"
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Copy scripts to correct location
Write-Host "Step 1/3: Copying scripts to correct location..." -ForegroundColor Yellow
$scripts_to_copy = @("smoke_test.ps1", "fix_toolwisz.ps1")
$copied_count = 0
foreach ($script in $scripts_to_copy) {
    $source_file = Join-Path $SourceDir $script
    $dest_file = Join-Path $DestDir $script
    
    if (Test-Path $source_file) {
        Copy-Item $source_file $dest_file -Force
        Write-Host "  [✓] Copied: $script" -ForegroundColor Green
        $copied_count++
    }
}

if ($copied_count -eq 0) {
    Write-Host "[✗] Failed to copy any scripts" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 2: Run smoke test
Write-Host "Step 2/3: Running smoke test..." -ForegroundColor Yellow
$smoke_test_path = Join-Path $DestDir "smoke_test.ps1"
if (Test-Path $smoke_test_path) {
    & $smoke_test_path
    $test_result = $LASTEXITCODE
} else {
    Write-Host "[✗] Smoke test not found at: $smoke_test_path" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Step 3: Run syntax fix (only if smoke test passed)
Write-Host "Step 3/3: Running syntax fix..." -ForegroundColor Yellow
$fix_toolwisz_path = Join-Path $DestDir "fix_toolwisz.ps1"
if ($test_result -eq 0) {
    Write-Host "Smoke test passed. Running syntax fix..." -ForegroundColor Green
    & $fix_toolwisz_path
} else {
    Write-Host "[⚠️] Smoke test failed. Skipping syntax fix." -ForegroundColor Yellow
}
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
if ($test_result -eq 0) {
    Write-Host "✅ Workflow completed successfully!" -ForegroundColor Green
} else {
    Write-Host "⚠️  Workflow completed with warnings." -ForegroundColor Yellow
}
Write-Host "========================================" -ForegroundColor Cyan
