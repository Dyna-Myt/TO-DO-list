# Builds Taskflow-Setup.exe, a Windows installer containing a portable Node.js
# runtime, the production app, and production dependencies. No admin rights needed.
#
# Prerequisites: Node.js/npm (to build the frontend), NSIS 3.x (makensis.exe),
# and internet access on the first run to download the portable Node.js binary.

$ErrorActionPreference = 'Stop'

$installerDir = $PSScriptRoot
$repo = Split-Path -Parent $installerDir
$work = Join-Path $env:TEMP 'taskflow-installer-build'
$app = Join-Path $work 'app'
$nodeVersion = '24.22.3'

if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory -Path $app | Out-Null

# 1. Portable Node.js runtime (node:sqlite is built in on Node 24).
$nodeExe = Join-Path $work 'node.exe'
Write-Host "Downloading Node.js $nodeVersion (win-x64)..."
Invoke-WebRequest -Uri "https://nodejs.org/dist/v$nodeVersion/win-x64/node.exe" -OutFile $nodeExe
Copy-Item $nodeExe (Join-Path $app 'node.exe')

# 2. Build the frontend and install production-only dependencies.
Push-Location $repo
try {
    npm ci --no-audit --no-fund
    npm run build
} finally {
    Pop-Location
}

Copy-Item (Join-Path $repo 'package.json'), (Join-Path $repo 'package-lock.json') $app
Copy-Item (Join-Path $repo 'server') $app -Recurse
Copy-Item (Join-Path $repo 'public') $app -Recurse
Copy-Item (Join-Path $repo 'dist') $app -Recurse

New-Item -ItemType Directory -Path (Join-Path $app 'data\reference') -Force | Out-Null
$referenceCsv = Join-Path $repo 'data\reference\household_tasks.csv'
if (Test-Path $referenceCsv) {
    Copy-Item $referenceCsv (Join-Path $app 'data\reference')
}

Push-Location $app
try {
    npm prune --omit=dev --no-audit --no-fund
} finally {
    Pop-Location
}

# 3. Launchers and instructions.
Copy-Item (Join-Path $installerDir 'launcher.vbs'),
          (Join-Path $installerDir 'stop.vbs'),
          (Join-Path $installerDir 'README.txt') $app

# 4. Installer icon (blue rounded square with a white T).
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap(64, 64)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.Clear([System.Drawing.Color]::Transparent)
$brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 45, 86, 210))
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddArc(0, 0, 16, 16, 180, 90)
$path.AddArc(48, 0, 16, 16, 270, 90)
$path.AddArc(48, 48, 16, 16, 0, 90)
$path.AddArc(0, 48, 16, 16, 90, 90)
$path.CloseFigure()
$g.FillPath($brush, $path)
$font = New-Object System.Drawing.Font('Segoe UI', 38, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$sf = New-Object System.Drawing.StringFormat
$sf.Alignment = [System.Drawing.StringAlignment]::Center
$sf.LineAlignment = [System.Drawing.StringAlignment]::Center
$g.DrawString('T', $font, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF(0, 0, 64, 64)), $sf)
$icon = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())
$stream = [System.IO.File]::Create((Join-Path $app 'taskflow.ico'))
$icon.Save($stream)
$stream.Close()
$g.Dispose(); $bmp.Dispose(); $icon.Dispose()

# 5. Compile with NSIS.
$makensis = Get-Command makensis -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $makensis) {
    foreach ($candidate in @('C:\Program Files (x86)\NSIS\makensis.exe', 'C:\Program Files\NSIS\makensis.exe')) {
        if (Test-Path $candidate) { $makensis = $candidate; break }
    }
}
if (-not $makensis) { throw 'NSIS makensis.exe not found. Install NSIS 3.x from https://nsis.sourceforge.io/Download' }

Copy-Item (Join-Path $installerDir 'taskflow.nsi') $work
& $makensis (Join-Path $work 'taskflow.nsi')
if ($LASTEXITCODE -ne 0) { throw "makensis failed with exit code $LASTEXITCODE" }

$output = Join-Path $installerDir 'Taskflow-Setup.exe'
Copy-Item (Join-Path $work 'Taskflow-Setup.exe') $output -Force
Write-Host "Built: $output"
