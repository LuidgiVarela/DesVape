param(
    [Parameter(Mandatory)][string]$Serial,
    [string]$ArtifactDirectory = (Join-Path $env:LOCALAPPDATA 'DesVapeDeviceLab'),
    [switch]$AllowEmulator
)

$ErrorActionPreference = 'Stop'
$package = 'br.com.desvape.desvape.deviceqa'
$activity = "$package/br.com.desvape.desvape.MainActivity"
$uiFile = '/data/local/tmp/desvape-deviceqa.xml'

function Invoke-Device {
    $result = & adb -s $Serial @args
    if ($LASTEXITCODE -ne 0) { throw "ADB failed: $($args[0])" }
    $result
}

if ((Invoke-Device get-state) -ne 'device') { throw 'Select a connected device.' }
if ((Invoke-Device shell getprop ro.kernel.qemu) -eq '1' -and !$AllowEmulator) {
    throw 'This is an emulator. Use -AllowEmulator only for a rehearsal.'
}
$abi = (Invoke-Device shell getprop ro.product.cpu.abi).Trim()
$apk = Join-Path $ArtifactDirectory "desvape-deviceqa-$abi.apk"
if (!(Test-Path -LiteralPath $apk)) { throw "Missing QA APK for $abi" }
Invoke-Device install -r $apk
Invoke-Device shell input keyevent KEYCODE_WAKEUP
Invoke-Device shell wm dismiss-keyguard
Invoke-Device shell am force-stop $package
Invoke-Device shell am start -W -n $activity | Select-String 'TotalTime|LaunchState'
"Model: $(Invoke-Device shell getprop ro.product.model), API: $(Invoke-Device shell getprop ro.build.version.sdk), ABI: $abi"
Invoke-Device shell cat /proc/meminfo | Select-String '^MemTotal'

$size = Invoke-Device shell wm size | Where-Object { $_ -match 'size: ' } | Select-Object -Last 1
if ($size -notmatch '(\d+)x(\d+)') { throw 'Unknown screen dimensions.' }
$width = [int]$Matches[1]
$height = [int]$Matches[2]
if ($width -gt $height) { throw 'Set the device to portrait before running.' }

function Get-ScreenNodes {
    $focus = Invoke-Device shell dumpsys window | Select-String 'mCurrentFocus'
    if ($focus -notmatch [regex]::Escape($package)) { throw 'QA app is outside the foreground.' }
    Invoke-Device shell uiautomator dump --compressed $uiFile | Out-Null
    try {
        [xml]$tree = (Invoke-Device shell cat $uiFile) -join ''
        $tree.SelectNodes('//node') | Where-Object package -EQ $package
    } finally {
        Invoke-Device shell rm -f $uiFile | Out-Null
    }
}

function Find-Control([string]$label) {
    $prefix = '^' + [regex]::Escape($label) + '(\s|$)'
    Get-ScreenNodes | Where-Object {
        $_.text -match $prefix -or $_.'content-desc' -match $prefix
    } | Select-Object -First 1
}

function Swipe-Screen([double]$x1, [double]$y1, [double]$x2, [double]$y2) {
    Invoke-Device shell input swipe ([int]($width*$x1)) ([int]($height*$y1)) ([int]($width*$x2)) ([int]($height*$y2)) 360
}

function Open-Control([string]$label, [switch]$Scroll) {
    for ($attempt=0; $attempt -lt 5; $attempt++) {
        $control = Find-Control $label
        if ($control.enabled -eq 'true' -and $control.bounds -match '\[(\d+),(\d+)\]\[(\d+),(\d+)\]') {
            Invoke-Device shell input tap ([int](([int]$Matches[1]+[int]$Matches[3])/2)) ([int](([int]$Matches[2]+[int]$Matches[4])/2))
            return
        }
        if ($Scroll) { Swipe-Screen 0.51 0.77 0.51 0.39 }
        else { Start-Sleep -Milliseconds 600 }
    }
    throw "QA control unavailable: $label"
}

function Measure-Scenario([string]$label, [scriptblock]$gesture) {
    $label
    Invoke-Device shell dumpsys gfxinfo $package reset | Out-Null
    & $gesture
    $summary = Invoke-Device shell dumpsys gfxinfo $package
    if ($summary -match 'Total frames rendered: [1-9]') {
        $summary | Select-String 'Total frames rendered|Janky frames:|95th percentile'
    } else {
        'Frame sample unavailable.'
    }
    Invoke-Device shell dumpsys meminfo $package | Select-String 'TOTAL PSS:'
}

function Measure-Scroll {
    for ($i=0; $i -lt 4; $i++){
        Swipe-Screen 0.51 0.77 0.51 0.37
        Swipe-Screen 0.51 0.37 0.51 0.77
    }
}

function Get-MascotEvents {
    $appPid = (Invoke-Device shell pidof $package | Select-Object -First 1).Trim()
    Invoke-Device logcat -d --pid=$appPid -s flutter:I |
        Select-String 'DVLAB mascot_presented'
}

function Wait-Mascot([int]$previousCount, [string]$screen) {
    for ($attempt = 0; $attempt -lt 12; $attempt++) {
        $events = @(Get-MascotEvents)
        if ($events.Count -gt $previousCount) {
            "$screen $($events[$previousCount].Line.Trim())"
            return $true
        }
        Start-Sleep -Seconds 1
    }
    Write-Warning "$screen did not report a 3D frame within the observation window."
    return $false
}

Start-Sleep -Seconds 5
if (!(Find-Control 'Hoje')) { throw 'Home not found. Use a Portuguese device locale.' }
$firstFrame = @(Wait-Mascot 0 'Home 3D')
$firstFrame | Where-Object { $_ -is [string] }
Measure-Scenario 'Home scroll' { Measure-Scroll }
$homeEventCount = @(Get-MascotEvents).Count
Open-Control 'Personalizar pinguim'
if (!(Find-Control 'Meu pinguim')) { throw 'Shop not opened.' }
$shopFrame = @(Wait-Mascot $homeEventCount 'Shop 3D')
$shopFrame | Where-Object { $_ -is [string] }
Measure-Scenario 'Mascot preview interaction' {
    for ($i=0; $i -lt 4; $i++) { Swipe-Screen 0.39 0.24 0.62 0.24 }
}
Measure-Scenario 'Shop scroll' { Measure-Scroll }
Invoke-Device shell input keyevent KEYCODE_BACK
foreach ($tab in @('Progresso', 'Comunidade', 'Perfil', 'Hoje')) { Open-Control $tab }
Open-Control 'Estou com vontade agora' -Scroll
Open-Control 'Pular'
foreach ($puzzle in @('Caminhos', 'Formas', 'Jardim de Pares', 'Detalhes')) {
    Open-Control $puzzle -Scroll
    if (!(Find-Control $puzzle) -or !(Find-Control 'Fases')) {
        throw "Puzzle board not confirmed: $puzzle"
    }
    Measure-Scenario "Puzzle: $puzzle" {
        Swipe-Screen 0.45 0.50 0.58 0.50
        Swipe-Screen 0.51 0.70 0.51 0.48
    }
    Open-Control 'Voltar'
}
$appPid = (Invoke-Device shell pidof $package | Select-Object -First 1).Trim()
$fatal = Invoke-Device logcat -d --pid=$appPid -s AndroidRuntime:E |
    Select-String 'FATAL EXCEPTION'
if ($fatal -or $firstFrame[-1] -ne $true -or $shopFrame[-1] -ne $true) {
    throw 'At least one renderer or process check failed. Review the device log.'
}
