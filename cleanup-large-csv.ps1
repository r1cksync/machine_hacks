# PowerShell script to delete CSV files larger than 50MB
# This script will search recursively through the kaggle folder and its subfolders

param(
    [switch]$WhatIf = $false,
    [switch]$Confirm = $true
)

# Set the size threshold (50MB in bytes)
$SizeThreshold = 50 * 1024 * 1024  # 50MB

# Get the script's directory (kaggle root folder)
$KaggleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "Searching for CSV files larger than 50MB in: $KaggleRoot" -ForegroundColor Yellow
Write-Host "Size threshold: $($SizeThreshold / 1MB) MB" -ForegroundColor Yellow
Write-Host ""

# Find all CSV files recursively
$LargeCSVFiles = Get-ChildItem -Path $KaggleRoot -Recurse -Filter "*.csv" | 
    Where-Object { $_.Length -gt $SizeThreshold }

if ($LargeCSVFiles.Count -eq 0) {
    Write-Host "No CSV files larger than 50MB found." -ForegroundColor Green
    exit 0
}

# Display files that will be deleted
Write-Host "Found $($LargeCSVFiles.Count) CSV file(s) larger than 50MB:" -ForegroundColor Red
Write-Host ""

foreach ($file in $LargeCSVFiles) {
    $SizeMB = [math]::Round($file.Length / 1MB, 2)
    $RelativePath = $file.FullName.Replace($KaggleRoot, ".")
    Write-Host "  $RelativePath ($SizeMB MB)" -ForegroundColor Red
}

Write-Host ""

# If WhatIf is specified, just show what would be deleted
if ($WhatIf) {
    Write-Host "WhatIf mode: No files will be deleted." -ForegroundColor Cyan
    exit 0
}

# Confirm deletion unless -Confirm:$false is specified
if ($Confirm) {
    $Response = Read-Host "Do you want to delete these files? (y/N)"
    if ($Response -notmatch "^[Yy]$") {
        Write-Host "Operation cancelled." -ForegroundColor Yellow
        exit 0
    }
}

# Delete the files
$DeletedCount = 0
$FailedCount = 0

foreach ($file in $LargeCSVFiles) {
    try {
        $RelativePath = $file.FullName.Replace($KaggleRoot, ".")
        Remove-Item $file.FullName -Force
        Write-Host "Deleted: $RelativePath" -ForegroundColor Green
        $DeletedCount++
    }
    catch {
        Write-Host "Failed to delete: $RelativePath - $($_.Exception.Message)" -ForegroundColor Red
        $FailedCount++
    }
}

Write-Host ""
Write-Host "Operation completed:" -ForegroundColor Yellow
Write-Host "  Files deleted: $DeletedCount" -ForegroundColor Green
Write-Host "  Files failed: $FailedCount" -ForegroundColor Red

if ($FailedCount -gt 0) {
    Write-Host ""
    Write-Host "Some files could not be deleted. They may be in use or you may lack permissions." -ForegroundColor Yellow
}
