param([string]$CrudUrl='http://10.0.2.2:3001', [string]$Environment='campus',[string]$SigningConfig='')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$version = ((Select-String -Path "$root/pubspec.yaml" -Pattern '^version: (.+)$').Matches[0].Groups[1].Value).Trim()
$tag = 'v' + $version.Split('+')[0]
$destination = Join-Path $root "build/releases/$tag"
$env:CLUB_SIGNING_CONFIG = if ($SigningConfig) { (Resolve-Path $SigningConfig).Path } else { Join-Path $root 'android/key.properties' }
if (!(Test-Path $env:CLUB_SIGNING_CONFIG)) { throw 'Run tool/prepare_signing.ps1 first.' }
$stage = Join-Path ([IO.Path]::GetTempPath()) ('screen-club-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage,$destination -Force | Out-Null
foreach ($part in 'lib','android','test','backend','tool','docs') {
  if (Test-Path "$root/$part") {
    & robocopy "$root/$part" "$stage/$part" /E /XD .gradle .kotlin .cxx build /XF key.properties *.jks *.keystore *.p12 *.iml local.properties /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "Could not stage $part" }
  }
}
Get-ChildItem -LiteralPath $root -File | Where-Object { $_.Name -match '^(pubspec\.(yaml|lock)|analysis_options.yaml|DEMO.cmd|.*\.md|\.gitignore|\.metadata)$' } | Copy-Item -Destination $stage
Push-Location $stage
try {
  $sources = Get-ChildItem -Force | Select-Object -ExpandProperty FullName
  Compress-Archive -Path $sources -DestinationPath "$destination/source.zip" -Force
  flutter pub get --offline
  if ($LASTEXITCODE -ne 0) { throw 'Offline pub get failed. Run flutter pub get first.' }
  foreach ($mode in 'real','fake','usb') {
    $fake = ($mode -eq 'fake').ToString().ToLowerInvariant()
    $symbols = "$stage/symbols-$mode"
    $url = if ($mode -eq 'usb') { 'http://127.0.0.1:3001' } else { $CrudUrl }
    $platforms = if ($mode -eq 'usb') { 'android-arm64' } else { 'android-arm64,android-x64' }
    flutter build apk --release --split-per-abi --no-pub --target-platform $platforms --obfuscate "--split-debug-info=$symbols" "--dart-define=USE_FAKES=$fake" "--dart-define=APP_VERSION=$version" "--dart-define=ENVIRONMENT=$Environment" "--dart-define=CRUD_URL=$url"
    if ($LASTEXITCODE -ne 0) { throw "Build failed for $mode" }
    Copy-Item 'build/app/outputs/flutter-apk/app-arm64-v8a-release.apk' "$destination/screen-club-$tag-$mode-arm64.apk"
    if ($mode -ne 'usb') {
      Copy-Item 'build/app/outputs/flutter-apk/app-x86_64-release.apk' "$destination/screen-club-$tag-$mode-x64.apk"
    }
    Compress-Archive -Path "$symbols/*" -DestinationPath "$destination/symbols-$mode.zip" -Force
  }
} finally {
  Pop-Location
  Remove-Item Env:CLUB_SIGNING_CONFIG
  $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
  $resolved = (Resolve-Path -LiteralPath $stage).Path
  if ([IO.Path]::GetDirectoryName($resolved) -eq $tempRoot -and [IO.Path]::GetFileName($resolved) -match '^screen-club-[0-9a-f]{32}$') {
    Remove-Item -LiteralPath $resolved -Recurse -Force
  }
}
