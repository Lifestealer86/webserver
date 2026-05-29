$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$envFile = Join-Path $PSScriptRoot ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^\s*([^#=]+)=(.*)$') {
            $name = $matches[1].Trim()
            $value = $matches[2].Trim().Trim('"')
            Set-Item -Path "env:$name" -Value $value
        }
    }
}

$registry = if ($env:WEBSRV_REGISTRY) { $env:WEBSRV_REGISTRY } else { "lifestealer86" }
$version = if ($env:WEBSRV_VERSION) { $env:WEBSRV_VERSION } else {
    if (Test-Path "VERSION") { (Get-Content "VERSION" -Raw).Trim() } else { "1.0.0" }
}
$imagePrefix = if ($env:WEBSRV_IMAGE_PREFIX) { $env:WEBSRV_IMAGE_PREFIX.Trim().TrimEnd('/') } else { "$registry/websrv" }

function Get-RemoteRef([string]$localRef) {
    $rest = $localRef -replace '^websrv/', ''
    $name, $tag = $rest -split ':', 2
    return "${imagePrefix}-${name}:${tag}"
}

Write-Host "[pull-images] registry=$registry version=$version"
Write-Host "[pull-images] WEBSRV_IMAGE_PREFIX=$imagePrefix"

Write-Host "[pull-images] server..."
docker pull "${imagePrefix}-server:${version}"

Write-Host "[pull-images] participant images..."
Get-Content "images.manifest" | ForEach-Object {
    $line = $_.Trim()
    if (-not $line -or $line.StartsWith("#")) { return }
    $remote = Get-RemoteRef $line
    Write-Host "  $remote -> $line"
    docker pull $remote
    docker tag $remote $line
}

Write-Host "[pull-images] done. Запуск: docker compose up -d"
