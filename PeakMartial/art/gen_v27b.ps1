Set-Location C:\Users\tyren\LOTM-export\PeakMartial\art
# v27 part 4b story paintings: jobs_v27b.json (built by gen_v27.py). Same style as gen_ui.ps1 (line 2 there). Skips files that exist, so it can be re-run.
$style = (Get-Content .\gen_ui.ps1 -TotalCount 2)[1] -replace '^\$style = ''', '' -replace '''$', ''
New-Item -ItemType Directory -Force out\screens, out\steps, out\items | Out-Null
$jobs = Get-Content .\jobs_v27b.json -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($p in $jobs.PSObject.Properties) {
  $f = $p.Name
  if (Test-Path $f) { continue }
  $before = Get-Date
  codex exec --skip-git-repo-check -c 'approval_policy="never"' "Generate exactly one image with your image generation tool, then stop. Do not read or write any files. SCENE: $($p.Value) $style" 2>&1 | Out-Null
  $img = Get-ChildItem "$env:USERPROFILE\.codex\generated_images" -Recurse -File | Where-Object LastWriteTime -gt $before | Sort-Object LastWriteTime | Select-Object -Last 1
  if ($img) { Copy-Item $img.FullName $f -Force; "$f OK $(Get-Date -Format HH:mm)" } else { "$f FAILED $(Get-Date -Format HH:mm)" }
}
"ALL DONE"
