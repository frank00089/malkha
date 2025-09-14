$profilePath = "$env:LOCALAPPDATA\CentBrowser\User Data\Default"
$targets = @("Login Data", "Web Data")
$backupPath = "$env:USERPROFILE\Desktop\CentBrowser_Backup"

try {
    $centProcesses = Get-Process -Name "chrome" -ErrorAction Stop | Where-Object { $_.Path -like "*CentBrowser*" }
    if ($centProcesses) {
        $centProcesses | Stop-Process -Force -ErrorAction Stop
        Write-Host "Cent Browser processes terminated." -ForegroundColor Green
        Start-Sleep -Seconds 2  # Ensure file locks are released
    } else {
        Write-Host "No Cent Browser processes found." -ForegroundColor Yellow
    }
} catch {
    Write-Host "Error stopping Cent Browser: $_" -ForegroundColor Red
}

if (!(Test-Path $profilePath)) {
    Write-Host "Profile path not found: $profilePath" -ForegroundColor Red
    exit
}

if (!(Test-Path $backupPath)) {
    try {
        New-Item -ItemType Directory -Path $backupPath -ErrorAction Stop | Out-Null
        Write-Host "Backup folder created: $backupPath" -ForegroundColor Green
    } catch {
        Write-Host "Failed to create backup folder: $_" -ForegroundColor Red
        exit
    }
}

foreach ($file in $targets) {
    $fullPath = Join-Path $profilePath $file
    if (Test-Path $fullPath) {
        try {
            Copy-Item $fullPath -Destination $backupPath -Force -ErrorAction Stop
            Write-Host "Backed up $file to $backupPath" -ForegroundColor Green
            Remove-Item $fullPath -Force -ErrorAction Stop
            Write-Host "$file deleted from $profilePath" -ForegroundColor Green
        } catch {
            Write-Host "Error processing $file: $_" -ForegroundColor Red
        }
    } else {
        Write-Host "$file not found in $profilePath" -ForegroundColor Yellow
    }
}

Write-Host "Script completed. All passwords and autofill data should be deleted (if files existed). Check backups at $backupPath." -ForegroundColor Cyan