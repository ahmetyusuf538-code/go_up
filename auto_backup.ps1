# Go Up - Auto Backup Script
# This script commits all changes and pushes to GitHub
# Scheduled to run every 30 minutes via Windows Task Scheduler

param(
    [string]$RepoPath = "C:\AP Teknik Birim\23PROJE\go_up"
)

Set-Location -LiteralPath $RepoPath

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm"
$hasChanges = $false

# Check for changes
$status = git status --porcelain 2>&1
if ($status) {
    $hasChanges = $true
}

if (-not $hasChanges) {
    # Write-Host "[$timestamp] No changes to backup"
    exit 0
}

try {
    git add -A
    $commitMsg = "auto-backup: $timestamp"
    git commit -m $commitMsg
    git push origin main 2>&1
    Write-Host "[$timestamp] Backup successful - changes pushed to GitHub"
} catch {
    Write-Host "[$timestamp] Backup FAILED: $_"
    # Try to push with force if needed
    try {
        git push origin main --force 2>&1
        Write-Host "[$timestamp] Force push successful"
    } catch {
        Write-Host "[$timestamp] Force push also failed"
    }
}
