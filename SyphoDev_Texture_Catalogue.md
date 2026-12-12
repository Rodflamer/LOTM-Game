# SyphoDev VFX Texture Pack — catalogue

Folder: `RobloxAssets/SyphoDev VFX Texture Pack` (2,431 PNG, 207 MB). Contact sheets per category in `_sheets/`.

## How to use
- All textures are **white/grey on transparency**: tint them with the emitter/Beam `Color`. Exceptions: `*_hot` (fire trails, fire, explosions) are pre-coloured orange/yellow, so tinting them only darkens them.
- Variant suffixes: `cel` = hard cel-shaded edge (anime look) · `glow` = bright core with bloom falloff (pair with LightEmission 1) · `soft` = blurred · `ink` = rough brushy/torn edge · `hot` = pre-coloured fire.
- **Flipbooks**: the filename ends in the grid (`_4x4` = 16 frames, `_8x8` = 64). Set ParticleEmitter `FlipbookLayout` to Grid4x4/Grid8x8, `FlipbookMode` OneShot for bursts (impacts, slashes, splashes) or Loop for `*_loop`, and match `Lifetime` to the frame count.
- **Beams** are 1024×256 strips: use with Beam `TextureMode` Wrap/Stretch and `TextureSpeed` to scroll.
- Upload the files you pick as **Image** assets (Open Cloud), then use `rbxassetid://<id>`.

## Families

| Folder | Families (count) | Size |
|---|---|---|
| `beams` (231) | beads (6), beads_glow (6), beads_soft (6), chain_band (4), chevrons (6), chevrons_glow (5), dashed (5), dashed_glow (5), energy_glow (12), energy_soft (12), fire_trail_hot (7), fire_trail_soft (7), helix (4), helix_glow (3), ink_stroke (6), ink_stroke_ink (6), laser_glow (5), laser_soft (6), lightning (10), lightning_glow (10), plasma_glow (8), plasma_soft (8), rune_band (6), rune_band_glow (6), sine (6), sine_glow (6), smoke_trail (5), smoke_trail_soft (6), sparkle_trail (6), sparkle_trail_glow (6), speed_streaks (6), speed_streaks_glow (6), streak (4), streak_glow (4), streak_soft (3), water_trail (1), water_trail_soft (3), zigzag (5), zigzag_glow (5) | 1024x256 |
| `flipbooks/cracks` (27) | crack_spread (9), crack_spread_glow (9), crack_spread_ink (9) | 1024x1024 |
| `flipbooks/fire` (91) | fire_burst (11), fire_burst_hot (11), fire_burst_ink (11), fire_burst_soft (11), fire_loop (9), fire_loop_hot (9), fire_loop_soft (8), fireball_loop (7), fireball_loop_hot (7), fireball_loop_soft (7) | 1024x1024 |
| `flipbooks/impacts` (93) | comic_pop (8), comic_pop_ink (8), explosion (11), explosion_hot (11), explosion_soft (11), impact (11), impact_glow (11), impact_ink (11), impact_soft (11) | 1024x1024 |
| `flipbooks/ink` (24) | ink_splash (12), ink_splash_ink (12) | 1024x1024 |
| `flipbooks/lightning` (50) | electric_orb (11), electric_orb_glow (11), lightning_fb (14), lightning_fb_glow (14) | 1024x1024 |
| `flipbooks/magic` (142) | black_hole (9), black_hole_glow (9), charge_in (11), charge_in_glow (11), heal_rise (9), heal_rise_glow (9), magic_poof (11), magic_poof_glow (11), magic_poof_soft (11), portal_loop (9), portal_loop_glow (9), portal_loop_ink (9), sigil_spin (12), sigil_spin_glow (12) | 1024x1024 |
| `flipbooks/shards` (36) | shatter (12), shatter_glow (12), shatter_ink (12) | 1024x1024 |
| `flipbooks/shockwaves` (62) | ripple_fb (8), ripple_fb_glow (8), shock_spiked (7), shock_spiked_glow (7), shockwave (7), shockwave_glow (6), shockwave_ink (11), shockwave_soft (8) | 1024x1024 |
| `flipbooks/slashes` (75) | claw_sweep (9), claw_sweep_glow (9), claw_sweep_ink (9), slash_sweep (12), slash_sweep_glow (12), slash_sweep_ink (12), slash_sweep_soft (12) | 1024x1024 |
| `flipbooks/smoke` (81) | dust_ground (12), dust_ground_soft (12), plume_loop (9), plume_loop_soft (9), smoke_puff_fb (13), smoke_puff_fb_ink (13), smoke_puff_fb_soft (13) | 1024x1024 |
| `flipbooks/specks` (81) | embers_rise (12), embers_rise_glow (12), sparks (14), sparks_glow (14), twinkle (10), twinkle_glow (9), twinkle_soft (10) | 1024x1024 |
| `flipbooks/water` (51) | bubbles_rise (9), bubbles_rise_glow (9), water_splash (11), water_splash_glow (11), water_splash_soft (11) | 1024x1024 |
| `flipbooks/wind` (46) | tornado_loop (5), tornado_loop_glow (5), wind_gust (12), wind_gust_glow (12), wind_gust_soft (12) | 1024x1024 |
| `sprites/cracks` (60) | crack (12), crack_glow (12), crack_ink (12), fissure (8), fissure_glow (8), fissure_ink (8) | 512x512 |
| `sprites/elements` (248) | bolt (10), bolt_glow (10), bolt_ink (10), bubbles (6), bubbles_glow (6), droplet (4), droplet_glow (4), droplet_soft (4), flame (12), flame_glow (12), flame_hot (12), flame_ink (12), flame_soft (12), leaf (8), leaf_ink (8), rays_glow (8), rays_soft (8), rock_chunk (7), rock_chunk_ink (7), snowflake (8), snowflake_glow (8), splash (8), splash_glow (8), splash_ink (8), tendril (8), tendril_ink (8), tendril_soft (8), wind_curl (8), wind_curl_glow (8), wind_curl_ink (8) | 512x512 |
| `sprites/flares` (58) | anamorphic_glow (8), anamorphic_soft (8), bokeh (6), bokeh_glow (6), bokeh_soft (6), flare_glow (12), flare_soft (12) | 512x512 |
| `sprites/impacts` (120) | comic_burst (10), comic_burst_glow (10), comic_burst_ink (10), hit_cross (8), hit_cross_glow (6), speed_lines (10), speed_lines_glow (10), splat (10), splat_ink (10), starburst (9), starburst_glow (9), starburst_ink (9), starburst_soft (9) | 512x512 |
| `sprites/masks` (45) | gradient_soft (15), noise_mask_soft (30) | 512x512 |
| `sprites/rings` (119) | ring (12), ring_dashed (10), ring_dashed_glow (10), ring_glow (12), ring_ink (12), ring_soft (12), ring_spiked (10), ring_spiked_glow (10), ring_spiked_ink (10), ripple (7), ripple_glow (7), ripple_soft (7) | 512x512 |
| `sprites/shapes` (98) | chevron (8), chevron_glow (8), chevron_ink (8), feather (7), feather_ink (7), feather_soft (7), heart (5), heart_glow (5), heart_soft (5), orb (5), orb_glow (5), orb_soft (4), petal (8), petal_ink (8), petal_soft (8) | 512x512 |
| `sprites/shards` (62) | glass (10), glass_glow (10), shard (14), shard_glow (14), shard_ink (14) | 512x512 |
| `sprites/sigils` (132) | hex_grid (8), hex_grid_glow (8), rune (24), rune_glow (24), rune_ink (24), sigil (22), sigil_glow (22) | 512x512 |
| `sprites/slashes` (124) | claw (10), claw_glow (10), claw_ink (10), slash (16), slash_cross (10), slash_cross_glow (10), slash_cross_ink (10), slash_glow (16), slash_ink (16), slash_soft (16) | 512x512 |
| `sprites/smoke` (62) | cloud (10), cloud_soft (10), smoke_puff (14), smoke_puff_ink (14), smoke_puff_soft (14) | 512x512 |
| `sprites/specks` (103) | dot (7), dot_glow (5), dot_soft (6), ember (7), ember_glow (7), ember_soft (7), speck_cluster (8), speck_cluster_glow (8), streak (8), streak_glow (8), streak_soft (8), wisp_glow (8), wisp_ink (8), wisp_soft (8) | 512x512 |
| `sprites/stars` (40) | star (10), star_glow (10), star_ink (10), star_soft (10) | 512x512 |
| `sprites/swirls` (70) | swirl (10), swirl_glow (10), swirl_ink (10), swirl_soft (10), vortex (10), vortex_glow (10), vortex_ink (10) | 512x512 |

## Good picks for existing abilities
- **Wind Charge (R):** `flipbooks/wind/wind_gust_*`, `sprites/elements/wind_curl_*`, `beams/speed_streaks_*`.
- **Void Orb (T):** `flipbooks/magic/black_hole_*`, `charge_in_*`, `portal_loop_*`, `sprites/swirls/vortex_*`, `sprites/rings/ring_spiked_*`.
- **Ice Stomp (G):** `sprites/shards/glass_*` and `shard_*`, `flipbooks/shards/shatter_*`, `sprites/cracks/fissure_*`, `sprites/elements/snowflake_*`, `flipbooks/smoke/dust_ground_*`.
- **Lightning Aura (H, to be redone):** `beams/lightning_*`, `flipbooks/lightning/electric_orb_*` and `lightning_fb_*`, `sprites/elements/bolt_*`.
- **Gun muzzle flash / hits:** `flipbooks/impacts/impact_glow_*`, `sprites/impacts/starburst_*`, `sprites/flares/flare_glow_*`, `flipbooks/specks/sparks_*`.
