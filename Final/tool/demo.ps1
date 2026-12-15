param([ValidateSet('real','fake','usb')][string]$Mode='real')
$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot/.."
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA/Android/Sdk" }
$adb = "$sdk/platform-tools/adb.exe"
$version = ((Select-String -Path pubspec.yaml -Pattern '^version: (.+)\+').Matches[0].Groups[1].Value)
$abi = if ($Mode -eq 'usb') { 'arm64' } else { 'x64' }
$apk = "build/releases/v$version/screen-club-v$version-$Mode-$abi.apk"
if (!(Test-Path $apk)) { throw "Missing $apk. Run tool/release.ps1 first." }
if ($Mode -ne 'fake') {
  function Test-ClubServer {
    try {
      $r = Invoke-WebRequest -UseBasicParsing http://127.0.0.1:3001/screenings -TimeoutSec 3
      $body = if ($r.Content -is [byte[]]) { [Text.Encoding]::UTF8.GetString($r.Content) } else { $r.Content }
      return $r.StatusCode -eq 200 -and $body.TrimStart().StartsWith('[')
    } catch { return $false }
  }
  if (!(Test-ClubServer)) {
    $desktop = "$env:LOCALAPPDATA/Programs/mockoon/Mockoon.exe"
    if ((Test-Path $desktop) -and !(Get-Process Mockoon -ErrorAction SilentlyContinue)) {
      Start-Process $desktop -ArgumentList ('"' + (Resolve-Path backend/mockoon.json).Path + '"') -WindowStyle Normal
    }
    Write-Host 'Mockoon Desktop: select Screen Club, click the green Play button, then Logs.'
    Write-Host "If missing, press Ctrl+O and open $PWD\backend\mockoon.json"
    Read-Host 'Press Enter when Screen Club is running on port 3001'
    if (!(Test-ClubServer)) { throw 'No /screenings list on port 3001. Check Mockoon.' }
  }
  Write-Host 'Mockoon /screenings OK. Open Logs to see requests from Android.'
}
if ($Mode -eq 'usb') {
  $target = '-d'
  & $adb $target reverse tcp:3001 tcp:3001
  if ($LASTEXITCODE) { throw 'Connect one USB debugging phone and authorize ADB.' }
} else {
  $target = '-e'
  if (!(& $adb devices | Select-String '^emulator-')) {
    $emulator = "$sdk/emulator/emulator.exe"
    if (!(& $emulator -list-avds | Select-String '^Pixel_7_API_35$')) {
      throw 'Start one x64 Android emulator first.'
    }
    Start-Process $emulator -ArgumentList '-avd Pixel_7_API_35' -WindowStyle Normal
  }
  $deadline = (Get-Date).AddMinutes(3)
  do {
    if ((Get-Date) -gt $deadline) { throw 'Check Android boot and adb devices.' }
    Start-Sleep -Seconds 2
    $boot = ''
    $devices = @(& $adb devices | Select-String '^emulator-\d+\s+device$')
    if ($devices.Count -gt 1) { throw 'Keep only one emulator running.' }
    if ($devices.Count -eq 1) {
      $boot = & $adb $target shell getprop sys.boot_completed
    }
  } until ($boot -eq '1')
}
& $adb $target install -r $apk
if ($LASTEXITCODE) { throw 'Installation failed. Check the device, ABI and existing signing key.' }
& $adb $target shell am start -S -n kz.screenclub.mobile/kz.screenclub.screen_club.MainActivity
if ($LASTEXITCODE) { throw 'Android could not launch Screen Club.' }
Write-Host "Screen Club $version / $Mode. Check Profile > About Screen Club."
