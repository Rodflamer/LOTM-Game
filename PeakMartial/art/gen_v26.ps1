Set-Location C:\Users\tyren\LOTM-export\PeakMartial\art
# v26 Phase E paintings. Same style as gen_ui.ps1 (line 2 there).
$style = (Get-Content .\gen_ui.ps1 -TotalCount 2)[1] -replace '^\$style = ''', '' -replace '''$', ''
New-Item -ItemType Directory -Force out\screens, out\paths, out\gacha | Out-Null
$item = ' Shown as ONE object or force, large and centred, glowing against the dark, like a treasure revealed. No text.'
$jobs = [ordered]@{
  'out\screens\loading.png' = 'the title view of a cultivation world: a lone cultivator on a cliff before an endless range of peaks under a huge pale moon, a river of gold Qi winding through the valleys'
  'out\screens\abode1.png' = 'a cultivator''s house being built at night: bare timber frame and scaffolding, workers as tiny silhouettes, lanterns on poles'
  'out\screens\abode2.png' = 'the same house half built: roof beams rising, spirit stones glowing in the foundations, Qi gathering in the air'
  'out\screens\abode3.png' = 'the same house finished, its roof tiles catching gold light, a burst of Qi rising from the courtyard in celebration'
  'out\screens\forest1.png' = 'the edge of an ancient spirit forest at night, giant twisted trees, glowing mushrooms, a hunter''s path going in'
  'out\screens\forest2.png' = 'deep inside a spirit forest, a clearing with a moonlit pool where spirit beasts drink, eyes glowing in the dark'
  'out\screens\forest3.png' = 'the heart of a spirit forest, one colossal glowing tree, its roots wrapped around a sleeping beast'
  'out\screens\rebirth_tree.png' = 'a vast celestial tree of rebirth growing out of a starry void, each branch ending in a small glowing soul-light'
  'out\screens\story_map.png' = 'an old painted map of a cultivation world on dark silk, mountains, rivers, sects and cities, faint gold roads linking them'
  'out\screens\hybrid.png' = 'two streams of Qi of different colours, one gold and one violet, spiralling together into one braid of light around a cultivator'
  'out\screens\nirvana.png' = 'a cultivator burning away in white and gold flame like a phoenix, ash rising, a brighter self forming inside the fire'
  'out\screens\reincarnate.png' = 'a soul light crossing a dark river on a small boat toward a great wheel of light in the sky, the shore of the old life behind'
  'out\screens\inventory.png' = 'the inside of a cultivator''s storage ring: an endless dark space with shelves of pills, scrolls, weapons and treasures floating in rows'
  'out\paths\beast.png' = 'the Beast path: a cultivator and a great spirit wolf standing together, the man''s shadow shaped like the beast'
  'out\paths\demon.png' = 'the Demon path: a cultivator wreathed in crimson and black flame, horns of shadow, a blood moon behind'
  'out\paths\human.png' = 'the Human path: a calm cultivator in plain robes meditating on a mountain, a sword across the knees, clear gold Qi'
  'out\paths\architect.png' = 'the Architect path: a cultivator drawing glowing formation circles and runes in the air, arrays turning around them'
  'out\paths\weaver.png' = 'the Weaver path: a cultivator spinning threads of fate like silver silk, the threads running out to the stars'
  'out\paths\none.png' = 'no path: a lone figure on an empty road at night, nothing given to them, only the road ahead and the stars'
  'out\gacha\fire.png' = 'a fire element: a swirling sphere of living flame' + $item
  'out\gacha\lightning.png' = 'a lightning element: a crackling ball of violet and white lightning' + $item
  'out\gacha\ice.png' = 'an ice element: a crystal of frost with snow spiralling around it' + $item
  'out\gacha\water.png' = 'a water element: a floating ball of clear water with a small current turning inside' + $item
  'out\gacha\dark.png' = 'a darkness element: an orb of black void with a violet rim, light bending into it' + $item
  'out\gacha\light.png' = 'a light element: a radiant orb of holy white-gold light' + $item
  'out\gacha\wood.png' = 'a wood and life element: a glowing green seed sprouting leaves and vines' + $item
  'out\gacha\earth.png' = 'an earth element: a floating chunk of rock and crystal with dust orbiting it' + $item
  'out\gacha\wind.png' = 'a wind element: a small tornado of pale air with leaves caught in it' + $item
  'out\gacha\metal.png' = 'a metal element: molten silver forming into blade shapes in the air' + $item
  'out\gacha\poison.png' = 'a poison element: a sickly green mist coiling around a drop of venom' + $item
  'out\gacha\star.png' = 'a star element: a tiny galaxy of stars swirling in the palm of the dark' + $item
  'out\gacha\sword.png' = 'a straight jian sword with a glowing edge, floating point down' + $item
  'out\gacha\saber.png' = 'a curved dao saber with a broad glowing blade' + $item
  'out\gacha\fist.png' = 'a pair of fist wraps and gauntlets crackling with gold Qi' + $item
  'out\gacha\staff.png' = 'a long cultivator''s staff topped with a glowing jade' + $item
  'out\gacha\whip.png' = 'a coiling chain whip with glowing links' + $item
  'out\gacha\dual.png' = 'twin short swords crossed, one gold and one silver' + $item
  'out\gacha\dagger.png' = 'a slim black dagger with a violet glint' + $item
  'out\gacha\bloodline.png' = 'a bloodline awakening: a drop of glowing blood with a dragon''s shape curling inside it' + $item
  'out\gacha\clan.png' = 'a clan: a great clan banner and ancestral hall crest glowing on dark silk' + $item
}
foreach ($f in $jobs.Keys) {
  if (Test-Path $f) { "$f skip"; continue }
  $before = Get-Date
  codex exec --skip-git-repo-check -c 'approval_policy="never"' "Generate exactly one image with your image generation tool, then stop. Do not read or write any files. SCENE: $($jobs[$f]). $style" 2>&1 | Out-Null
  $img = Get-ChildItem "$env:USERPROFILE\.codex\generated_images" -Recurse -File | Where-Object LastWriteTime -gt $before | Sort-Object LastWriteTime | Select-Object -Last 1
  if ($img) { Copy-Item $img.FullName $f -Force; "$f OK $(Get-Date -Format HH:mm)" } else { "$f FAILED" }
}
