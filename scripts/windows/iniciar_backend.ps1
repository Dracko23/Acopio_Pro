# Inicia ASP.NET Core SyncApi usando variables de entorno (sin credenciales en codigo).
$ErrorActionPreference = 'Stop'
$apiDir = (Resolve-Path (Join-Path $PSScriptRoot '..\..\backend_net\LactoRuta.SyncApi')).Path

if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Write-Error ".NET SDK no esta instalado. Instala .NET 9 SDK y reintenta."
}
if ([string]::IsNullOrWhiteSpace($env:ConnectionStrings__PostgreSql)) {
    Write-Error "Define la variable de entorno ConnectionStrings__PostgreSql antes de ejecutar este script. Consulta docs/GUIA_BACKEND_WINDOWS.md."
}
if ([string]::IsNullOrWhiteSpace($env:DatabaseProvider)) {
    $env:DatabaseProvider = 'PostgreSql'
}
if ([string]::IsNullOrWhiteSpace($env:ASPNETCORE_URLS)) {
    $env:ASPNETCORE_URLS = 'http://0.0.0.0:5050'
}

Write-Host "Iniciando LactoRuta.SyncApi en $env:ASPNETCORE_URLS (modo local)." -ForegroundColor Cyan
Write-Host "Nota: nunca publiques tokens ni cadenas de conexion." -ForegroundColor Yellow

Push-Location $apiDir
try {
    dotnet run --no-launch-profile
} finally {
    Pop-Location
}
