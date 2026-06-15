$source = "C:\laragon\www\ai-track"
$destination = "C:\laragon\www\ai-track\smtn-cpanel-deploy.zip"
$tempDir = "C:\laragon\www\ai-track\temp_deploy_structure"

$excludePatterns = @(
    "backend\node_modules\*",
    "node_modules\*",
    ".git\*",
    "*.log",
    "*.txt",
    "*.err",
    "*.md",
    "*.zip",
    "start-backend.ps1",
    "track.html",
    "api-test.html",
    "env",
    "SMTN_Database_tare6139_smtn.sql",
    "SMTN_Tables_Complementaires.sql",
    "database.sql",
    "create-deploy.ps1",
    "DEPLOYMENT_GUIDE.md"
)

# Clean up temp directory
if (Test-Path $tempDir) {
    Remove-Item $tempDir -Recurse -Force
}
New-Item -ItemType Directory -Path $tempDir | Out-Null

# Copy files preserving structure
$files = Get-ChildItem -Path $source -Recurse -File | Where-Object {
    $fullName = $_.FullName.Substring($source.Length + 1)
    $shouldExclude = $false
    foreach ($pattern in $excludePatterns) {
        if ($fullName -like $pattern) {
            $shouldExclude = $true
            break
        }
    }
    -not $shouldExclude
}

foreach ($file in $files) {
    $relativePath = $file.FullName.Substring($source.Length + 1)
    $destPath = Join-Path $tempDir $relativePath
    $destDir = Split-Path $destPath -Parent
    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }
    Copy-Item $file.FullName -Destination $destPath -Force
}

# Create zip from temp directory
Set-Location $tempDir
if (Test-Path $destination) {
    Remove-Item $destination -Force
}
Compress-Archive -Path * -DestinationPath $destination -Force

# Cleanup
Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "Deployment package created: $destination"
Write-Host "Files included: $($files.Count)"