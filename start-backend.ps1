$backendPath = "$PSScriptRoot\backend"

# Ensure MySQL is running
$mysqlbin = "C:\laragon\bin\mysql\mysql-8.4.3-winx64\bin"
$test = & "$mysqlbin\mysql.exe" -u root -e "SELECT 1" 2>$null
if (-not $?) {
  Write-Output "Starting MySQL..."
  Start-Process -FilePath "$mysqlbin\mysqld.exe" -WorkingDirectory "C:\laragon\data\mysql" -WindowStyle Hidden
  Start-Sleep -Seconds 4
}

# Seed database
Write-Output "Seeding database..."
Set-Location $backendPath
node seed 2>&1 | Out-Null

# Start Node server
Write-Output "Starting API server on http://localhost:5000"
$env:PORT = 5000
node server.js
