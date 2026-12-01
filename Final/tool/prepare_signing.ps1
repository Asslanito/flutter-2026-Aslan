$ErrorActionPreference = 'Stop'
$android = Join-Path $PSScriptRoot '../android'
$key = Join-Path $android 'club-release.jks'
$config = Join-Path $android 'key.properties'
if ((Test-Path $key) -or (Test-Path $config)) { throw 'Signing files already exist. Keep the existing key for upgrades.' }
$keytool = Get-Command keytool -ErrorAction SilentlyContinue
if ($keytool) { $binary = $keytool.Source } else { $binary = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe' }
$bytes = New-Object byte[] 32
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
$env:CLUB_SIGNING_PASSWORD = [Convert]::ToBase64String($bytes)
try {
  & $binary -genkeypair -storetype PKCS12 -keystore $key -storepass:env CLUB_SIGNING_PASSWORD -keypass:env CLUB_SIGNING_PASSWORD -alias club -keyalg RSA -keysize 3072 -validity 10000 -dname 'CN=Screen Club, OU=Mobile Development'
  if ($LASTEXITCODE -ne 0) { throw 'keytool failed' }
  $entries = @('storeFile=club-release.jks','keyAlias=club',"storePassword=$env:CLUB_SIGNING_PASSWORD","keyPassword=$env:CLUB_SIGNING_PASSWORD")
  [IO.File]::WriteAllLines($config,$entries)
} finally { Remove-Item Env:CLUB_SIGNING_PASSWORD }
