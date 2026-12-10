param([string]$Device)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    if (!(Test-Path -LiteralPath '.env.staging.json')) {
        throw 'Siapkan .env.staging.json sesuai README.md.'
    }
    $deviceArgs = @()
    if ($Device) { $deviceArgs = @('-d', $Device) }
    flutter run --debug --dart-define-from-file=.env.staging.json @deviceArgs
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
