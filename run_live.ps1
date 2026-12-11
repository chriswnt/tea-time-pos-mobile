param([string]$Device)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $deviceArgs = @()
    if ($Device) { $deviceArgs = @('-d', $Device) }
    flutter run @deviceArgs
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
