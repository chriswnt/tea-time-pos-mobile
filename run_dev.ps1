param([string]$Device)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $deviceArgs = @()
    if ($Device) { $deviceArgs = @('-d', $Device) }
    flutter run --debug --dart-define=DEV_MOCK=true @deviceArgs
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
