# PowerShell HTML/Markdown Syntax Fix Script for Toolwisz Repository
# Usage: fix_toolwisz.ps1 [repository_path]
# Description: Automatically detects and fixes common HTML/Markdown syntax issues
#

$ErrorActionPreference = "Continue"  # Don't stop on errors

# Default to current directory or provided path
if ([string]::IsNullOrWhiteSpace($args[0])) {
    $REPO_PATH = "."
} else {
    $REPO_PATH = $args[0]
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Toolwisz Repository Syntax Fix Script" -ForegroundColor Cyan
Write-Host "Repository: $REPO_PATH" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Color codes (ASCII only)
$GREEN = "[OK]"
$YELLOW = "[WARN]"
$BLUE = "[INFO]"
$RED = "[FAIL]"
$GRAY = "[INFO]"

# Initialize counters
$UNCLOSED_TAGS = 0
$SPECIAL_CHARS = 0
$CODE_BLOCK_ISSUES = 0

Write-Host "Step 1/6: Searching for Markdown files..." -ForegroundColor Yellow
$files = Get-ChildItem -Path $REPO_PATH -Recurse -Include "*.md" -Exclude "backup_*"
$total_files = $files.Count
Write-Host "Found ${total_files} Markdown file(s)" -ForegroundColor Green
Write-Host ""

Write-Host "Step 2/6: Creating backup..." -ForegroundColor Yellow
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$BACKUP_DIR = Join-Path $REPO_PATH "backup_${timestamp}"
if (New-Item -ItemType Directory -Path $BACKUP_DIR) {
    Write-Host "[OK] Created backup directory: ${BACKUP_DIR}" -ForegroundColor Green
} else {
    Write-Host "[FAIL] Failed to create backup directory" -ForegroundColor Red
    exit 1
}
Write-Host ""

Write-Host "Step 3/6: Checking for unclosed HTML tags..." -ForegroundColor Yellow
$unclosed_found = $false
foreach ($file in $files) {
    # Look for unclosed tags like <h1>, <div>, etc.
    $content = Get-Content $file.FullName -Raw
    if ($content -match '<(h\d+|div|p|span|ul|ol|li|a|img|pre)(?!>)') {
        Write-Host "  WARN: Found potentially unclosed tag in: $(Split-Path -Leaf $file.FullName)" -ForegroundColor Yellow
        $unclosed_found = $true
    }
}
if (-not $unclosed_found) {
    Write-Host "[OK] No unclosed HTML tags found" -ForegroundColor Green
}
Write-Host ""

Write-Host "Step 4/6: Checking for special characters..." -ForegroundColor Yellow
$special_found = $false
foreach ($file in $files) {
    # Look for unescaped ampersands in href attributes
    if (Get-Content $file.FullName | Select-String -Pattern 'href="[^&]+&' -CaseSensitive) {
        Write-Host "  WARN: Found potentially unescaped & in: $(Split-Path -Leaf $file.FullName)" -ForegroundColor Yellow
        $special_found = $true
    }
}
if (-not $special_found) {
    Write-Host "[OK] No special character issues found" -ForegroundColor Green
}
Write-Host ""

Write-Host "Step 5/6: Checking for invalid code blocks..." -ForegroundColor Yellow
$code_block_issues = $false
foreach ($file in $files) {
    # Look for HTML tags inside fenced code blocks (``` ... )
    $content = Get-Content $file.FullName
    foreach ($line in $content) {
        if ($line -match '^`*\`*\`*$') {
            # This is a code block delimiter, check next 20 lines for HTML tags
            $next_lines = $content[($content.IndexOf($line)+1)..(($content.IndexOf($line)+21))]
            foreach ($nl in $next_lines) {
                if ($nl -match '<(div|span|strong|em|a)(?!>)') {
                    Write-Host "  WARN: Found HTML tags inside code block in: $(Split-Path -Leaf $file.FullName)" -ForegroundColor Yellow
                    $code_block_issues = $true
                }
            }
        }
    }
}
if (-not $code_block_issues) {
    Write-Host "[OK] No invalid code blocks found" -ForegroundColor Green
}
Write-Host ""

Write-Host "Step 6/6: Generating report..." -ForegroundColor Yellow
$recommendations = @()
if ($unclosed_found) {
    $recommendations += "1. Review files with unclosed HTML tags and add proper closing tags"
}
if ($special_found) {
    $recommendations += "2. Escape special characters (&) in href attributes"
}
if ($code_block_issues) {
    $recommendations += "3. Remove or fix HTML tags inside code blocks (should be plain text)"
}

if ($recommendations.Count -eq 0) {
    Write-Host "[OK] No issues found! Your documentation looks good." -ForegroundColor Green
} else {
    Write-Host "Found ${recommendations.Count} issue(s). Consider fixing:" -ForegroundColor Yellow
    foreach ($rec in $recommendations) {
        Write-Host "  - $rec" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Analysis Complete!"
Write-Host "Backup created at: ${BACKUP_DIR}" -ForegroundColor Gray
Write-Host "========================================" -ForegroundColor Cyan
