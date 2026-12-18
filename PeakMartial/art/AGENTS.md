# Peak Martial story art (instructions for Codex)

You are painting the pictures that play on Peak Martial's cinema screen (`ReplicatedStorage.XianCinema`).
Peak Martial is a text cultivation game on Roblox: a 35-year-old dies in their apartment, meets a white figure
called Xian in a White Room, and wakes in a world of sects, spirit beasts, demons and old thrones.

## What to make
Work through `ART_LIST.md` from the top, one image per row. Tier 1 covers every chapter in the game on its own,
so finish it before anything else. Skip rows already marked done in `manifest.json`.

## How every image must look
- **Size:** 1920 x 1080 PNG (16:9). The game crops the edges, so keep the subject and any faces in the middle third.
- **Style:** painted wuxia and xianxia scenery in ink wash with soft colour. Layered mountains, mist and clear silhouettes.
  It must match the title screen: ink mountains at night, a pale moon, drifting mist, and warm gold light against deep purple and indigo.
- **Darkness (approved by the owner):** every image is a NIGHT scene, as dark as the title screen: a near-black
  indigo and purple sky (about #0b0912 to #1d1730), silhouetted mountains, thin mist, a small pale moon. At least
  60% of the picture is deep shadow, and the edges and corners fall to near-black (a strong vignette).
  The place's own colour is only a TINT inside that darkness, never a bright wash.
- **Light:** one small warm gold light (a lantern, a window, a fire, Qi) is the brightest thing in the frame, near the middle.
- **People:** the player character is never shown face-on. Show them from behind or as a small figure in the scene,
  in plain robes, because every player looks different. Other characters can be shown.
- **Never:** text, letters, logos or watermarks; UI; gore; anything from an existing game, film, anime or book
  (no recognisable characters, costumes or settings); modern brands.
- **One tint per place type**, laid over the dark night palette:
  town warm brown, temple dusk violet, wild deep green, ruin grey stone, war red smoke, throne royal purple,
  archive night blue, road ochre dust, cave dark slate.
- **Keep it moody, not cluttered:** a strong silhouette reads on a phone.

## Output
- Save each image to `out/<tier>/<key>.png`. Keys are in ART_LIST.md, for example `out/places/temple.png`.
- After each image, add or update its entry in `manifest.json`:
  `{ "kind": "places|steps|arcs|acts", "key": "<key>", "file": "out/...png", "prompt": "<the prompt you used>", "status": "done" }`
- **Do not upload anything to Roblox, and do not edit any `.luau` file.** Claude uploads the finished images (after the
  owner says yes) and wires the ids into `Cin.ART`.

## Before you start a tier
Paint the first image of the tier and stop, so the owner can approve the look. After that, finish the tier.
