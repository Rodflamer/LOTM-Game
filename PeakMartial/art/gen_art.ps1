Set-Location C:\Users\tyren\LOTM-export\PeakMartial\art
# Always-on chapter art (v28 part 20). Rebuilds the chapter list and both job lists from the current story, then paints what is missing:
# part 57's list first (title screen per realm, the modern world, the drop; each job carries its own style), then hard mode (out\hard\, style_hard.txt, its own look), then the regular story (out\chapters\, the gen_ui.ps1 style). Skips files that exist.
# Waits out Codex usage limits (checks every 15 min); a job that fails 3 times is skipped until the next run.
Push-Location ..; lune run art/dump_chapters.luau | Out-Null; Pop-Location
python gen_v57.py; python gen_hard.py; python gen_v28e.py
$regular = (Get-Content .\gen_ui.ps1 -TotalCount 2)[1] -replace '^\$style = ''', '' -replace '''$', ''
$hard = (Get-Content .\style_hard.txt -Raw).Trim()
# Every new painting is also copied here, under the same subfolder: Studio may only upload from RobloxAssets (the user's choice, 2026-12-22). Once a painting is in the game its copy here can go.
$share = 'C:\Users\tyren\OneDrive\Documents\RobloxAssets\PeakMartialArt\New'
function Copy-Share($f) { $to = Join-Path $share ($f -replace '^out[\\/]', ''); New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null; Copy-Item $f $to -Force }
New-Item -ItemType Directory -Force out\chapters, out\hard, out\home, out\modern, out\drop, out\market | Out-Null
foreach ($set in @(@('jobs_v57.json', '', 'modern|drop'), @('jobs_hard.json', $hard, '.'), @('jobs_v57.json', '', '.'), @('jobs_v28e.json', $regular, '.'))) {
  $style = $set[1]
  $jobs = Get-Content $set[0] -Raw -Encoding UTF8 | ConvertFrom-Json
  foreach ($p in $jobs.PSObject.Properties) {
    $f = $p.Name
    if ($f -notmatch $set[2]) { continue }          # 2026-12-27: the opening pages come before everything else
    if (Test-Path $f) { continue }
    $tries = 0
    while ($true) {
      $before = Get-Date
      $out = codex exec --skip-git-repo-check -c 'approval_policy="never"' "Generate exactly one image with your image generation tool, then stop. Do not read or write any files. SCENE: $($p.Value -replace '["\u201C\u201D]', "'") $style" 2>&1 | Out-String
      $img = Get-ChildItem "$env:USERPROFILE\.codex\generated_images" -Recurse -File | Where-Object LastWriteTime -gt $before | Sort-Object LastWriteTime | Select-Object -Last 1
      if ($img) { Copy-Item $img.FullName $f -Force; Copy-Share $f; "$f OK $(Get-Date -Format 'MM-dd HH:mm')"; break }
      if ($out -match 'usage limit') { "usage limit, waiting 15 min $(Get-Date -Format 'MM-dd HH:mm')"; Start-Sleep -Seconds 900; continue }
      $tries++
      if ($tries -ge 3) { "$f FAILED $(Get-Date -Format 'MM-dd HH:mm')"; break }
    }
  }
}
"ALL DONE"
