$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
$stage = Join-Path ([IO.Path]::GetTempPath()) ('club-check-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
function Assert-ClubCheck([string]$label) {
  if ($LASTEXITCODE -ne 0) { throw "$label failed with exit code $LASTEXITCODE" }
}
Push-Location $root
try {
  foreach ($part in 'lib','test','tool','analysis_options.yaml','pubspec.yaml','pubspec.lock') {
    Copy-Item $part -Destination $stage -Recurse
  }
  Set-Location $stage
  flutter pub get --offline
  Assert-ClubCheck 'Offline dependencies'
  flutter analyze --no-pub
  Assert-ClubCheck 'Analyzer'
  dart format --output=none --set-exit-if-changed .
  Assert-ClubCheck 'Format'
  & "$env:ProgramFiles/Git/bin/bash.exe" tool/check_layers.sh
  Assert-ClubCheck 'Architecture'
  flutter test --no-pub --reporter expanded
  Assert-ClubCheck 'Tests'
} finally {
  Pop-Location
  $resolved = (Resolve-Path -LiteralPath $stage).Path
  if ([IO.Path]::GetDirectoryName($resolved) -eq [IO.Path]::GetTempPath().TrimEnd('\') -and
      [IO.Path]::GetFileName($resolved) -match '^club-check-[0-9a-f]{32}$') {
    Remove-Item -LiteralPath $resolved -Recurse -Force
  }
}
