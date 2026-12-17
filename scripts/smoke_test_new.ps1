# PowerShell Smoke Test Script for Toolwisz Repository
# Usage: smoke_test.ps1 [repository_path]
# Description: Quick sanity check for repository health and basic functionality
#

$ErrorActionPreference = "Stop"

# Default to current directory or provided path
if ([string]::IsNullOrWhiteSpace($args[0])) {
    $REPO_PATH = "."
} else {
    $REPO_PATH = $args[0]
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Toolwisz Repository Smoke Test" -ForegroundColor Cyan
Write-Host "Repository: $REPO_PATH" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Color codes (ASCII only)
$GREEN = "[OK]"
$YELLOW = "[WARN]"
$BLUE = "[INFO]"
$RED = "[FAIL]"

# Initialize counters
$PASSED = 0
$FAILED = 0
$WARNINGS = 0

Write-Host "Test 1/6: Checking repository existence..." -ForegroundColor Yellow
if (Test-Path $REPO_PATH) {
    Write-Host "$GREEN Repository directory exists$NC"
    $PASSED++
} else {
    Write-Host "$RED Repository directory not found$NC"
    $FAILED++
}

Write-Host "Test 2/6: Checking README.md..." -ForegroundColor Yellow
if (Test-Path "$REPO_PATH\README.md") {
    Write-Host "$GREEN README.md exists$NC"
    $PASSED++
} else {
    Write-Host "$RED README.md not found$NC"
    $FAILED++
}

Write-Host "Test 3/6: Checking git initialization..." -ForegroundColor Yellow
if (Test-Path "$REPO_PATH\.git") {
    Write-Host "$GREEN Git repository initialized$NC"
    $PASSED++
} else {
    Write-Host "$RED Git not initialized$NC"
    $FAILED++
}

Write-Host "Test 4/6: Testing basic git operations..." -ForegroundColor Yellow
try {
    Set-Location $REPO_PATH
    if (git status -s) {
        Write-Host "$GREEN Git operations functional$NC"
        $PASSED++
    } else {
        Write-Host "$WARN Git exists but may be empty$NC"
        $WARNINGS++
    }
} catch {
    Write-Host "$RED Git operations failed: $_$NC"
    $FAILED++
}

Write-Host "Test 5/6: Checking critical documentation files..." -ForegroundColor Yellow
$critical_files = @("README.md", "LICENSE")
$missing_files = 0
foreach ($file in $critical_files) {
    if (Test-Path "$REPO_PATH\$file") {
        # File exists, skip
    } else {
        Write-Host "  INFO: $file missing" -ForegroundColor Yellow
        $missing_files++
    }
}
if ($missing_files -eq 0) {
    Write-Host "$GREEN All critical files present$NC"
    $PASSED++
} else {
    Write-Host "$WARN Some critical files missing ($missing_files)$NC"
    $WARNINGS++
}

Write-Host "Test 6/6: Checking repository structure..." -ForegroundColor Yellow
$total_files = (Get-ChildItem -Path $REPO_PATH -Recurse -File | Measure-Object).Count
$md_files = (Get-ChildItem -Path $REPO_PATH -Recurse -Include "*.md" -Exclude "backup_*" | Measure-Object).Count
if ($total_files -gt 0) {
    Write-Host "$GREEN Repository has $total_files files ($md_files markdown)$NC"
    $PASSED++
} else {
    Write-Host "$RED Repository is empty or corrupted$NC"
    $FAILED++
}

Write-Host ""
Write-Host "========================================"
Write-Host "Smoke Test Results"
Write-Host "========================================"
Write-Host "Passed:  $GREEN$PASSED$NC"
Write-Host "Failed:  $RED$FAILED$NC"
Write-Host "Warnings:$YELLOW$WARNINGS$NC"
Write-Host ""

if ($FAILED -eq 0) {
    Write-Host "$GREEN All critical tests passed!$NC"
    exit 0
} else {
    Write-Host "$RED Some tests failed. Please review.$NC"
    exit 1
}
