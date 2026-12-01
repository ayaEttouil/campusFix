param(
    [string]$ApiBaseUrl = 'http://localhost:8080',
    [int]$WebPort = 4200
)

$ErrorActionPreference = 'Stop'

$flutter = 'C:\Users\ayaet\flutter\bin\flutter.bat'
$project = 'C:\Users\ayaet\campusFix\mobile_campusfix'

if (-not (Test-Path $flutter)) {
    Write-Host "Flutter est introuvable : $flutter" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path "$project\web\index.html")) {
    Write-Host 'Support web absent, création...' -ForegroundColor Yellow
    Push-Location $project
    try {
        & $flutter create --platforms=web .
    } finally {
        Pop-Location
    }
}

$urlSante = "$ApiBaseUrl/v3/api-docs"
try {
    Invoke-WebRequest -Uri $urlSante -UseBasicParsing -TimeoutSec 3 | Out-Null
    Write-Host "Backend joignable : $urlSante" -ForegroundColor Green
} catch {
    Write-Host "Attention : backend non joignable sur $urlSante" -ForegroundColor Yellow
    Write-Host 'Démarre d’abord backend_campusfix\run-demo.bat.' -ForegroundColor Yellow
}

# Ouvre le navigateur dès que le serveur web écoute sur le port choisi.
$ouverture = @"
for (`$i = 0; `$i -lt 120; `$i++) {
    Start-Sleep -Seconds 2
    try {
        `$client = New-Object System.Net.Sockets.TcpClient
        `$client.Connect('127.0.0.1', $WebPort)
        `$client.Close()
        Start-Process 'http://localhost:$WebPort'
        break
    } catch { }
}
"@
$encoded = [Convert]::ToBase64String(
    [Text.Encoding]::Unicode.GetBytes($ouverture)
)
Start-Process -FilePath 'powershell.exe' `
    -ArgumentList '-NoProfile', '-WindowStyle', 'Hidden', '-EncodedCommand', $encoded `
    | Out-Null

Push-Location $project
try {
    Write-Host ''
    Write-Host 'Installation des dépendances Flutter...'
    & $flutter pub get
    if ($LASTEXITCODE -ne 0) {
        exit 1
    }

    Write-Host ''
    Write-Host "Démarrage du serveur web : http://localhost:$WebPort"
    Write-Host "API_BASE_URL = $ApiBaseUrl"
    Write-Host ''
    Write-Host 'Le navigateur va s’ouvrir automatiquement.'
    Write-Host 'Dans la console Flutter : r = hot reload, R = hot restart, q = quitter.'
    Write-Host ''

    & $flutter run -d web-server --web-port=$WebPort --web-hostname=127.0.0.1 "--dart-define=API_BASE_URL=$ApiBaseUrl"
} finally {
    Pop-Location
}
