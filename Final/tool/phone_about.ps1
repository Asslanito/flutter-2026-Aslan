$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot/.."
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA/Android/Sdk" }
$adb = "$sdk/platform-tools/adb.exe"
$device = & $adb -d get-state
if ($LASTEXITCODE -or $device -ne 'device') { throw 'Connect one authorized USB Android phone.' }
$focus = & $adb -d shell dumpsys window | Select-String 'mCurrentFocus=.*kz\.screenclub\.mobile'
if (!$focus) { throw 'Open Screen Club on the phone first.' }
$remote = '/sdcard/Download/club-about-' + [guid]::NewGuid().ToString('N') + '.png'
$output = 'docs/screenshot_about_phone.png'
if (Test-Path $output) { throw "Keep the previous capture or rename $output first." }
Write-Host 'Open Profile > About Screen Club on the phone. Hide private notifications.'
if ((Read-Host 'Type ABOUT when the release version and hosts are visible') -ne 'ABOUT') { return }
& $adb -d shell screencap -p $remote
if ($LASTEXITCODE) { throw 'Could not capture the phone screen.' }
& $adb -d pull $remote $output
if ($LASTEXITCODE) { throw 'Could not copy the screenshot.' }
Write-Host "Saved $output. Verify the image before sharing it."
