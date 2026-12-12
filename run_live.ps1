param([string]$Device, [switch]$Usb, [switch]$Production)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    if ($Usb -and $Production) {
        throw 'Pilih salah satu: -Usb untuk backend lokal atau -Production untuk Render.'
    }
    $deviceArgs = @()
    if ($Device) { $deviceArgs = @('-d', $Device) }
    if ($Usb) {
        if (-not $Device) { throw 'Pilih ID ponsel dari adb devices dengan -Device.' }
        adb -s $Device reverse tcp:3000 tcp:3000
        if ($LASTEXITCODE -ne 0) { throw 'Gagal meneruskan port 3000 ke ponsel melalui ADB.' }
        $deviceArgs += '--dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1'
    } elseif ($Production) {
        $deviceArgs += '--dart-define=API_BASE_URL=https://tea-time-pos-api.onrender.com/api/v1'
    }
    flutter run @deviceArgs
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
