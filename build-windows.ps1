# build-windows.ps1
# Reproducible local build of the SalesDashboard Windows x64 desktop app.
# Usage:  powershell -ExecutionPolicy Bypass -File .\build-windows.ps1
# Output: electron-release\SalesDashboard-win32-x64.zip

$ErrorActionPreference = "Stop"
$ZipName = "SalesDashboard-win32-x64.zip"

Set-Location $PSScriptRoot

function Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }

# --- 1. Check prerequisites -------------------------------------------------
Step "Checking Node.js and npm"
$node = Get-Command node -ErrorAction SilentlyContinue
$npmCmd = Get-Command npm -ErrorAction SilentlyContinue
if (-not $node -or -not $npmCmd) {
  Write-Host "FATAL: Node.js and npm are required. Install Node.js LTS (x64) from https://nodejs.org and re-run." -ForegroundColor Red
  exit 1
}
$nodeVersion = (& node --version) -replace '^v',''
$nodeMajor = [int]($nodeVersion.Split('.')[0])
Write-Host "node $($nodeVersion), npm $(& npm --version)"
if ($nodeMajor -lt 18) {
  Write-Host "FATAL: Node.js 18 or newer is required (found $nodeVersion)." -ForegroundColor Red
  exit 1
}

# --- 2. Remove any stale/placeholder release artifacts -----------------------
Step "Cleaning previous release artifacts"
foreach ($p in @(
  "electron-release\$ZipName",
  "public\downloads\$ZipName",
  "public\download\$ZipName"
)) {
  if (Test-Path $p) {
    $len = (Get-Item $p).Length
    if ($len -lt 4096) {
      Write-Host "Deleting placeholder/stale file $p ($len bytes)"
    } else {
      Write-Host "Deleting previous release file $p ($len bytes)"
    }
    Remove-Item $p -Force
  }
}
# Placeholder LFS pointers are 134-byte text files; a real zip is ~121 MB.
if (Test-Path "electron-release\SalesDashboard-win32-x64") {
  Write-Host "Removing previous packaged folder electron-release\SalesDashboard-win32-x64"
  Remove-Item "electron-release\SalesDashboard-win32-x64" -Recurse -Force
}

# --- 3. Install dependencies -------------------------------------------------
Step "Installing dependencies (npm install)"
& npm install
if ($LASTEXITCODE -ne 0) { Write-Host "FATAL: npm install failed." -ForegroundColor Red; exit 1 }
# Ensures the Electron Windows x64 runtime binary is downloaded locally.
Step "Ensuring Electron 37 Windows x64 runtime is present"
& npm install electron@37.0.0 --no-save
if ($LASTEXITCODE -ne 0) { Write-Host "FATAL: Electron install failed." -ForegroundColor Red; exit 1 }

# --- 4. Build the production frontend ---------------------------------------
Step "Building production frontend (vite build for Electron)"
& npm run build:electron
if ($LASTEXITCODE -ne 0) { Write-Host "FATAL: frontend build failed." -ForegroundColor Red; exit 1 }
if (-not (Test-Path "electron-dist\index.html")) {
  Write-Host "FATAL: electron-dist\index.html not found after build." -ForegroundColor Red
  exit 1
}

# --- 5. Package Electron for Windows x64 ------------------------------------
Step "Packaging Electron app for Windows x64"
& npx electron-packager . SalesDashboard --platform=win32 --arch=x64 --out=electron-release --overwrite `
  --ignore='node_modules' --ignore='^/src' --ignore='^/public' --ignore='^/dist' --ignore='^/electron-release' `
  --ignore='^/\.env' --ignore='^/\.gitignore' --ignore='^/\.gitattributes' --ignore='^/\.prettierignore' `
  --ignore='^/\.prettierrc' --ignore='^/AGENTS\.md' --ignore='^/bun\.lock' --ignore='^/bunfig\.toml' `
  --ignore='^/components\.json' --ignore='^/eslint\.config\.js' --ignore='^/package-lock\.json' `
  --ignore='^/tsconfig\.json' --ignore='^/vite\.config\.ts' --ignore='^/vite\.electron\.config\.ts' `
  --ignore='^/build-windows\.ps1' --ignore='^/\.lovable'
if ($LASTEXITCODE -ne 0) { Write-Host "FATAL: electron-packager failed." -ForegroundColor Red; exit 1 }

$pkgDir = "electron-release\SalesDashboard-win32-x64"
$exePath = Join-Path $pkgDir "SalesDashboard.exe"
if (-not (Test-Path $exePath)) {
  Write-Host "FATAL: SalesDashboard.exe not found at $exePath" -ForegroundColor Red
  exit 1
}
$exeLen = (Get-Item $exePath).Length
if ($exeLen -lt 50MB) {
  Write-Host "FATAL: SalesDashboard.exe is only $exeLen bytes; packaging produced a stub." -ForegroundColor Red
  exit 1
}
Write-Host "SalesDashboard.exe present ($([math]::Round($exeLen/1MB,1)) MB)"

# --- 6. Include the Excel data files ----------------------------------------
Step "Staging Excel workbooks into the package"
$destData = Join-Path $pkgDir "data\raw"
New-Item -ItemType Directory -Force -Path $destData | Out-Null
Copy-Item "data\raw\*.xlsx" $destData -Force
Get-ChildItem $destData | ForEach-Object { Write-Host "  $($_.Name)" }

# --- 7. Create the ZIP --------------------------------------------------------
Step "Creating $ZipName"
$zipPath = "electron-release\$ZipName"
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Compress-Archive -Path "$pkgDir\*" -DestinationPath $zipPath -CompressionLevel Optimal

# --- 8. Validate ---------------------------------------------------------------
Step "Validating ZIP archive"
Add-Type -AssemblyName System.IO.Compression.FileSystem
try {
  $zip = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path $zipPath))
  $entryCount = $zip.Entries.Count
  $hasExe = $zip.Entries | Where-Object { $_.FullName -eq "SalesDashboard.exe" }
  $zip.Dispose()
} catch {
  Write-Host "FATAL: ZIP could not be opened - $_" -ForegroundColor Red
  exit 1
}
if (-not $hasExe) {
  Write-Host "FATAL: SalesDashboard.exe is missing from the ZIP." -ForegroundColor Red
  exit 1
}
Write-Host "ZIP contains $entryCount entries incl. SalesDashboard.exe"

$zipLen = (Get-Item $zipPath).Length
if ($zipLen -lt 100MB) {
  Write-Host "FATAL: ZIP is only $zipLen bytes - expected ~121 MB. Aborting." -ForegroundColor Red
  exit 1
}

# --- 9. Report ------------------------------------------------------------------
Step "Release report"
$sha256 = (Get-FileHash $zipPath -Algorithm SHA256).Hash.ToLower()
Write-Host ("ZIP path      : {0}" -f (Resolve-Path $zipPath))
Write-Host ("ZIP size      : {0} bytes ({1:N1} MB)" -f $zipLen, ($zipLen/1MB))
Write-Host ("ZIP entries   : $entryCount")
Write-Host ("SHA-256       : $sha256")
Write-Host ("Executable    : SalesDashboard.exe ($([math]::Round($exeLen/1MB,1)) MB)")
Write-Host ""
Write-Host "SUCCESS: $ZipName created and validated." -ForegroundColor Green
Write-Host "NOTE: The app has not been executed on Windows by this script."
Write-Host "Unzip, run SalesDashboard.exe; if SmartScreen warns choose More info -> Run anyway."
