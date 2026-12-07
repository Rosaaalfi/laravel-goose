$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$goose = Get-Command goose -ErrorAction SilentlyContinue
if ($goose) {
    $gooseExe = $goose.Source
} else {
    $gooseExe = Join-Path $root "tools\goose-v2026.5-windows-x64\goose.exe"
}

if (-not (Test-Path $gooseExe)) {
    throw "Goose executable not found: $gooseExe"
}

$debugDir = Join-Path $root "target\debug"
$releaseDir = Join-Path $root "target\releases"
New-Item -ItemType Directory -Force -Path $debugDir | Out-Null
New-Item -ItemType Directory -Force -Path $releaseDir | Out-Null

foreach ($sourceDir in @("src", "http", "crypto", "tests")) {
    $artifactDir = Join-Path $root $sourceDir
    Get-ChildItem -LiteralPath $artifactDir -Recurse -File |
        Where-Object { $_.Extension -eq ".exe" -or $_.Extension -eq ".pdb" } |
        Remove-Item -Force
}

$source = Join-Path $root "http\server.goose"
& $gooseExe build --debug -o (Join-Path $debugDir "server.exe") $source
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $gooseExe build -o (Join-Path $releaseDir "server.exe") $source
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
