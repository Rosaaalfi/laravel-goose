param(
    [Parameter(Mandatory = $true)]
    [string]$Version
)

$ErrorActionPreference = "Stop"

if ($Version -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') {
    throw "Version must contain only letters, numbers, dots, underscores, and hyphens."
}

$root = Split-Path -Parent $PSScriptRoot
$server = Join-Path $root "target\releases\server.exe"
if (-not (Test-Path -LiteralPath $server -PathType Leaf)) {
    throw "Release server executable not found: $server"
}

$releaseDir = Join-Path $root "target\releases"
New-Item -ItemType Directory -Force -Path $releaseDir | Out-Null
$archive = Join-Path $releaseDir "laravel-goose-$Version-windows-x64.zip"
$checksum = "$($archive).sha256"
$stage = Join-Path ([System.IO.Path]::GetTempPath()) "laravel-goose-package-$([guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Force -Path $stage | Out-Null

try {
    Copy-Item -LiteralPath $server -Destination (Join-Path $stage "server.exe")
    Copy-Item -LiteralPath (Join-Path $root "README.md") -Destination $stage
    Copy-Item -LiteralPath (Join-Path $root "LICENSE") -Destination $stage

    $files = @(
        @{ Source = "README.md"; Destination = "example\goose\README.md" },
        @{ Source = "app.goose"; Destination = "example\goose\app.goose" },
        @{ Source = "server.goose"; Destination = "example\goose\server.goose" },
        @{ Source = "server_test.goose"; Destination = "example\goose\server_test.goose" },
        @{ Source = "frontend\package.json"; Destination = "example\goose\frontend\package.json" },
        @{ Source = "frontend\package-lock.json"; Destination = "example\goose\frontend\package-lock.json" },
        @{ Source = "frontend\vite.config.js"; Destination = "example\goose\frontend\vite.config.js" },
        @{ Source = "frontend\index.html"; Destination = "example\goose\frontend\index.html" },
        @{ Source = "frontend\src\App.svelte"; Destination = "example\goose\frontend\src\App.svelte" },
        @{ Source = "frontend\src\main.js"; Destination = "example\goose\frontend\src\main.js" },
        @{ Source = "frontend\src\style.css"; Destination = "example\goose\frontend\src\style.css" }
    )

    foreach ($file in $files) {
        $source = Join-Path (Join-Path $root "example\goose") $file.Source
        if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
            throw "Release package source file not found: $source"
        }
        $destination = Join-Path $stage $file.Destination
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
        Copy-Item -LiteralPath $source -Destination $destination
    }

    Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $archive -CompressionLevel Optimal -Force
    $hash = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
    $line = "$hash  $(Split-Path -Leaf $archive)"
    Set-Content -LiteralPath $checksum -Value $line -Encoding Ascii
    Write-Output "Packaged $archive"
    Write-Output "Checksum: $checksum"
}
finally {
    if (Test-Path -LiteralPath $stage -PathType Container) {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
