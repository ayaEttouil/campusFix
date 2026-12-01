param(
    [string]$ApiBaseUrl = 'http://10.0.2.2:8080',
    [string]$EmulatorId = 'Pixel_9',
    [switch]$NoLaunch,
    [switch]$AdbReverse,
    [switch]$WipeData
)

$ErrorActionPreference = 'Stop'

$flutter = 'C:\Users\ayaet\flutter\bin\flutter.bat'
$project = 'C:\Users\ayaet\campusFix\mobile_campusfix'
$adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
$emulator = Join-Path $env:LOCALAPPDATA 'Android\Sdk\emulator\emulator.exe'

function Get-AndroidDevice {
    $sortie = & $flutter devices --machine 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($sortie)) {
        return $null
    }

    try {
        $appareils = $sortie | ConvertFrom-Json
    } catch {
        return $null
    }

    return $appareils | Where-Object {
        $_.isSupported -eq $true -and (
            $_.targetPlatform -like 'android*' -or
            $_.id -like 'emulator-*'
        )
    } | Select-Object -First 1
}

function Wait-EmulatorBooted([string]$deviceId) {
    if (-not (Test-Path $adb)) {
        return
    }
    if (-not $deviceId.StartsWith('emulator-')) {
        return
    }

    Write-Host 'Attente du démarrage complet d’Android...'
    for ($i = 0; $i -lt 90; $i++) {
        $etat = & $adb -s $deviceId shell getprop sys.boot_completed 2>$null
        if ($etat -match '1') {
            Start-Sleep -Seconds 2
            return
        }
        Start-Sleep -Seconds 2
    }
    throw "L’émulateur $deviceId n’a pas terminé son démarrage."
}

if (-not (Test-Path $flutter)) {
    Write-Host "Flutter est introuvable : $flutter" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $project)) {
    Write-Host "Projet Flutter introuvable : $project" -ForegroundColor Red
    exit 1
}

$appareil = Get-AndroidDevice

if (-not $appareil -and -not $NoLaunch) {
    Write-Host "Lancement à froid de l’émulateur '$EmulatorId'..." -ForegroundColor Cyan
    Write-Host 'L’ancien état/snapshot de l’émulateur ne sera pas restauré.'

    if (Test-Path $emulator) {
        $argumentsEmulateur = @(
            '-avd', $EmulatorId,
            '-no-snapshot-load'
        )
        if ($WipeData) {
            $argumentsEmulateur += '-wipe-data'
            Write-Host 'Effacement des données de l’émulateur demandé (-WipeData).' -ForegroundColor Yellow
        }
        Start-Process -FilePath $emulator -ArgumentList $argumentsEmulateur | Out-Null
    } else {
        & $flutter emulators --launch $EmulatorId
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Impossible de lancer l’émulateur '$EmulatorId'." -ForegroundColor Red
            Write-Host 'Émulateurs disponibles :'
            & $flutter emulators
            exit 1
        }
    }

    Write-Host 'Recherche de l’émulateur (max 4 minutes)...'
    for ($i = 0; $i -lt 120; $i++) {
        Start-Sleep -Seconds 2
        $appareil = Get-AndroidDevice
        if ($appareil) {
            break
        }
    }
}

if (-not $appareil) {
    Write-Host 'Aucun appareil Android détecté.' -ForegroundColor Red
    Write-Host 'Vérifie avec :'
    Write-Host '  flutter emulators'
    Write-Host '  flutter devices'
    Write-Host '  flutter doctor'
    exit 1
}

Write-Host "Appareil détecté : $($appareil.name) ($($appareil.id))" -ForegroundColor Green

Wait-EmulatorBooted $appareil.id

if ($AdbReverse) {
    if (-not (Test-Path $adb)) {
        Write-Host "adb est introuvable : $adb" -ForegroundColor Red
        exit 1
    }
    if ($ApiBaseUrl -eq 'http://10.0.2.2:8080') {
        $ApiBaseUrl = 'http://127.0.0.1:8080'
    }
    Write-Host 'Configuration de adb reverse tcp:8080 -> tcp:8080...'
    & $adb -s $appareil.id reverse tcp:8080 tcp:8080 | Out-Null
}

$portBackend = '8080'
if ($ApiBaseUrl -match ':(\d+)') {
    $portBackend = $Matches[1]
}
$urlSante = "http://localhost:$portBackend/v3/api-docs"

try {
    Invoke-WebRequest -Uri $urlSante -UseBasicParsing -TimeoutSec 3 | Out-Null
    Write-Host "Backend joignable : $urlSante" -ForegroundColor Green
} catch {
    Write-Host "Attention : backend non joignable sur $urlSante" -ForegroundColor Yellow
    Write-Host 'Démarre d’abord backend_campusfix\run-demo.bat.' -ForegroundColor Yellow
}

Push-Location $project
try {
    Write-Host ''
    Write-Host 'Installation des dépendances Flutter...'
    & $flutter pub get
    if ($LASTEXITCODE -ne 0) {
        exit 1
    }

    Write-Host ''
    Write-Host "Lancement de l’application sur $($appareil.id)"
    Write-Host "API_BASE_URL = $ApiBaseUrl"
    Write-Host 'Si une ancienne application est visible, ferme-la : CampusFix va être installé et lancé.'
    Write-Host ''

    & $flutter run -d $appareil.id "--dart-define=API_BASE_URL=$ApiBaseUrl"
} finally {
    Pop-Location
}
