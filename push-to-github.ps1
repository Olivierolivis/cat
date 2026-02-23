<#
Simple PowerShell helper to initialize, commit and push this repo to a GitHub remote.
Usage: open PowerShell in the project folder and run: .\push-to-github.ps1

This script expects Git to be installed and configured on your machine.
If Git is not installed, install it from https://git-scm.com/downloads
#>

$remoteUrl = 'https://github.com/Olivierolivis/cat.git'
$branch = 'main'

function ExitWith($msg) { Write-Host $msg -ForegroundColor Red; exit 1 }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    ExitWith 'Git not found. Install Git and rerun this script: https://git-scm.com/downloads'
}

Write-Host "Using remote: $remoteUrl" -ForegroundColor Cyan

try {
    git rev-parse --is-inside-work-tree > $null 2>&1
} catch {
    Write-Host 'No git repo detected — initializing repository' -ForegroundColor Yellow
    git init
}

Write-Host 'Staging files...' -ForegroundColor Cyan
git add .

Write-Host 'Committing changes...' -ForegroundColor Cyan
git commit -m "Add hospital static site and README" 2>$null || Write-Host 'No changes to commit.' -ForegroundColor Yellow

# add or update remote
$existing = git remote get-url origin 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "Updating existing remote 'origin' (was: $existing)" -ForegroundColor Cyan
    git remote set-url origin $remoteUrl
} else {
    Write-Host "Adding remote 'origin' -> $remoteUrl" -ForegroundColor Cyan
    git remote add origin $remoteUrl
}

Write-Host "Pushing to origin/$branch (you may be prompted for credentials)..." -ForegroundColor Cyan
git branch -M $branch
git push -u origin $branch

if ($LASTEXITCODE -eq 0) { Write-Host 'Push completed.' -ForegroundColor Green } else { Write-Host 'Push failed. Check credentials or remote access.' -ForegroundColor Red }

Write-Host "Notes: For HTTPS push you may need to use a GitHub Personal Access Token (PAT) or Git Credential Manager. For SSH, replace the remote URL with an SSH URL (git@github.com:Olivierolivis/cat.git) after adding your SSH key to GitHub." -ForegroundColor Gray
