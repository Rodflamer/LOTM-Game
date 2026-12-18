Set-Location C:\Users\tyren\LOTM-export\PeakMartial\art
# v28 part 13: one painting per chapter (jobs_v28e.json, built by gen_v28e.py). Skips files that exist, so it can be re-run.
# Waits out Codex usage limits (checks every 15 min) instead of skipping; a job that fails 3 times for another reason is skipped.
$style = (Get-Content .\gen_ui.ps1 -TotalCount 2)[1] -replace '^\$style = ''', '' -replace '''$', ''
New-Item -ItemType Directory -Force out\chapters | Out-Null
$jobs = Get-Content .\jobs_v28e.json -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($p in $jobs.PSObject.Properties) {
  $f = $p.Name
  if (Test-Path $f) { continue }
  $tries = 0
  while ($true) {
    $before = Get-Date
    $out = codex exec --skip-git-repo-check -c 'approval_policy="never"' "Generate exactly one image with your image generation tool, then stop. Do not read or write any files. SCENE: $($p.Value) $style" 2>&1 | Out-String
    $img = Get-ChildItem "$env:USERPROFILE\.codex\generated_images" -Recurse -File | Where-Object LastWriteTime -gt $before | Sort-Object LastWriteTime | Select-Object -Last 1
    if ($img) { Copy-Item $img.FullName $f -Force; "$f OK $(Get-Date -Format 'MM-dd HH:mm')"; break }
    if ($out -match 'usage limit') { "usage limit, waiting 15 min $(Get-Date -Format 'MM-dd HH:mm')"; Start-Sleep -Seconds 900; continue }
    $tries++
    if ($tries -ge 3) { "$f FAILED $(Get-Date -Format 'MM-dd HH:mm')"; break }
  }
}
"ALL DONE"
