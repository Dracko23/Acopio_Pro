# Inicia la aplicacion Flutter en modo Debug sin necesitar keystore Release.
param(
    [string]$Device = ''
)
$ErrorActionPreference = 'Stop'
$appDir = (Resolve-Path (Join-Path $PSScriptRoot '..\..\mobile_app')).Path

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Error "Flutter no esta instalado o no se encuentra en PATH. Consulta docs/GUIA_INSTALACION_WINDOWS.md."
}

Push-Location $appDir
try {
    Write-Host "Instalando dependencias en: $appDir" -ForegroundColor Cyan
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw "Error en flutter pub get" }

    Write-Host "`nDispositivos disponibles:" -ForegroundColor Cyan
    flutter devices

    if ($Device -ne '') {
        flutter run -d $Device
    } else {
        flutter run
    }
} finally {
    Pop-Location
}
