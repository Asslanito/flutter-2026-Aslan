$files = Get-ChildItem lib -Recurse -Filter *.dart
$bad = @()
foreach ($file in $files) {
  $path = $file.FullName.Replace('\','/')
  $text = Get-Content -LiteralPath $file.FullName -Raw
  if ($text.Contains('package:http') -and $path -notmatch '/core/api/|_repository\.dart$') { $bad += $path }
  if ($text.Contains('package:flutter/material') -and $path -match '/core/api/|_(model|repository)\.dart$') { $bad += $path }
}
if ($bad.Count) { $bad; exit 1 }
