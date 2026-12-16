param(
    [string]$OutputDirectory = (Join-Path $env:LOCALAPPDATA 'DesVapeDeviceLab')
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$scratch = Join-Path $env:TEMP ("dv-lab-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA/Android/Sdk" }
$buildTools = Join-Path $sdk 'build-tools/36.0.0'
$debugKey = Join-Path $env:USERPROFILE '.android/debug.keystore'
if (!(Test-Path -LiteralPath $debugKey)) { throw 'Android local debug key is required for signing the lab APKs.' }

function Edit-LabFile([string]$path, [string]$before, [string]$after) {
    $content = [IO.File]::ReadAllText($path)
    if (!$content.Contains($before)) { throw "Expected build marker missing in $path" }
    [IO.File]::WriteAllText($path, $content.Replace($before, $after), [Text.UTF8Encoding]::new($false))
}

New-Item -ItemType Directory -Path $scratch,$OutputDirectory -Force | Out-Null
$OutputDirectory = (Resolve-Path -LiteralPath $OutputDirectory).Path
$archive = Join-Path $scratch 'source.zip'
git -C $root archive --format=zip -o $archive HEAD
if ($LASTEXITCODE -ne 0) { throw 'Could not archive committed sources.' }
tar.exe -xf $archive -C $scratch
if ($LASTEXITCODE -ne 0) { throw 'Could not extract committed sources.' }

$gradle = Join-Path $scratch 'android/app/build.gradle.kts'
Edit-LabFile $gradle 'applicationId = "br.com.desvape.desvape"' 'applicationId = "br.com.desvape.desvape.deviceqa"'
$manifest = Join-Path $scratch 'android/app/src/main/AndroidManifest.xml'
Edit-LabFile $manifest '<manifest xmlns:android="http://schemas.android.com/apk/res/android">' '<manifest xmlns:android="http://schemas.android.com/apk/res/android" xmlns:tools="http://schemas.android.com/tools">'
Edit-LabFile $manifest '<uses-permission android:name="android.permission.INTERNET" />' '<uses-permission android:name="android.permission.INTERNET" tools:node="remove" /><uses-permission android:name="com.android.vending.BILLING" tools:node="remove" />'
Edit-LabFile $manifest 'android:scheme="br.com.desvape.desvape"' 'android:scheme="br.com.desvape.desvape.deviceqa"'
Edit-LabFile $manifest 'android:label="DesVape"' 'android:label="DesVape Device QA"'

$mascot = Join-Path $scratch 'lib/shared/widgets/mascot_3d_view.dart'
Edit-LabFile $mascot '  bool _presented = false;' '  bool _presented = false;
  final Stopwatch _labLoad = Stopwatch()..start();'
Edit-LabFile $mascot "            setState(() => _presented = true);" '            print("DVLAB mascot_presented interactive=${widget.interactive} ms=${_labLoad.elapsedMilliseconds}");
            setState(() => _presented = true);'

Push-Location $scratch
try {
    flutter pub get --offline
    if ($LASTEXITCODE -ne 0) { throw 'Could not resolve cached Flutter dependencies.' }
    flutter build apk --release --no-pub --split-per-abi --target tool/mascot/shop_preview.dart
    if ($LASTEXITCODE -ne 0) { throw 'Release fixture build failed.' }
    foreach ($abi in @('arm64-v8a', 'armeabi-v7a', 'x86_64')) {
        $unsigned = Join-Path $scratch "build/app/outputs/flutter-apk/app-$abi-release.apk"
        $apk = Join-Path $OutputDirectory "desvape-deviceqa-$abi.apk"
        & "$buildTools/apksigner.bat" sign --ks $debugKey --ks-pass pass:android --key-pass pass:android --ks-key-alias androiddebugkey --out $apk $unsigned
        if ($LASTEXITCODE -ne 0) { throw "Lab signing failed for $abi" }
        $badging = & "$buildTools/aapt2.exe" dump badging $apk
        if ($LASTEXITCODE -ne 0 -or !($badging -match "^package: name='br\.com\.desvape\.desvape\.deviceqa'") -or ($badging -match "^uses-permission: name='(android\.permission\.INTERNET|com\.android\.vending\.BILLING)'")) {
            throw "Invalid isolation in APK for $abi"
        }
        Get-FileHash -LiteralPath $apk -Algorithm SHA256 | Select-Object Hash, Path
    }
} finally {
    Pop-Location
    Write-Output "Build scratch: $scratch"
}
