# Verifica herramientas en Windows 10/11 sin instalar programas ni modificar politicas.
$ErrorActionPreference = 'Continue'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
Write-Host "=== LactoRuta Tarija V8.3 - Verificacion de entorno Windows ===" -ForegroundColor Cyan
Write-Host "Proyecto: $root"

$checks = @(
    @{ Name = 'Git'; Cmd = 'git'; Args = '--version' },
    @{ Name = 'Flutter'; Cmd = 'flutter'; Args = '--version' },
    @{ Name = 'Dart'; Cmd = 'dart'; Args = '--version' },
    @{ Name = 'DotNet SDK'; Cmd = 'dotnet'; Args = '--version' },
    @{ Name = 'Java (keytool)'; Cmd = 'keytool'; Args = '-help' },
    @{ Name = 'ADB'; Cmd = 'adb'; Args = 'version' },
    @{ Name = 'PostgreSQL (psql)'; Cmd = 'psql'; Args = '--version' }
)

foreach ($c in $checks) {
    $cmd = Get-Command $c.Cmd -ErrorAction SilentlyContinue
    if ($null -eq $cmd) {
        Write-Host "[FALTA] $($c.Name) ($($c.Cmd))" -ForegroundColor Yellow
    } else {
        Write-Host "[OK]    $($c.Name): $($cmd.Source)" -ForegroundColor Green
    }
}

$localProps = Join-Path $root 'mobile_app\android\local.properties'
if (Test-Path $localProps) {
    Write-Host "[OK]    android/local.properties presente" -ForegroundColor Green
} else {
    Write-Host "[AVISO] Falta mobile_app/android/local.properties (se crea al ejecutar flutter doctor o abrir Android Studio)" -ForegroundColor Yellow
}

$keyProps = Join-Path $root 'mobile_app\android\key.properties'
if (Test-Path $keyProps) {
    Write-Host "[OK]    android/key.properties presente (no subir a Git)" -ForegroundColor Green
} else {
    Write-Host "[INFO]  Sin android/key.properties (solo necesario para APK Release; Debug funciona sin el)" -ForegroundColor Cyan
}

Write-Host "`nSugerencia siguiente: ejecuta 'flutter doctor -v' desde mobile_app." -ForegroundColor Cyan
