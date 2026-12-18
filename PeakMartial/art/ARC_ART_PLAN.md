# Story arc art plan (draft, 2026-12-18)

The cinema screen picks the most specific painting it has: `steps[chapter id]`, then `arcs[arc title]`, then `acts[act number]`, then the place painting. Today every chapter already has a place painting (27, three per place). This plan adds paintings that belong to one story.

Codex paints about one image a minute in the established dark ink-wash style. You import them, then Claude wires the ids (XianArt `STEPS` for chapters, `Cin.ART.arcs` for arcs, `Cin.ART.acts` for acts).

## What could be painted

| Group | Images | What each shows | Wired as |
|---|---|---|---|
| A. Beginnings not yet painted | 28 | Architect and Weaver wake-ups, and each of the 26 hybrid beginnings | `steps` (`ar_wake`, `wv_wake`, `hz_<hybrid>_wake`) |
| B. Shared-world landmarks | about 12 | Crossroads of Three Winds, the Throne gate, the Last Warden, the Deliberation, the Council of Seven, the Abyss and Ren Shu, the Eastern Door, the First Archive, the North, the Ninth Hour | `steps` |
| C. Crossroads (timed choices) | 4 | The Knife at the Three Winds, The Empty Seat, The Ninth Hour, The Guide's Throat | `steps` |
| D. Endings | 38 named + 52 hybrid | One closing image per ending | `steps` |
| E. Personal arcs | 68 | One image per arc, most played first (list in `ART_LIST.md`, tier 3) | `arcs` |
| F. New v27 stories | about 22 | The 8 hand-written branches, 9 "get rid of the game" scenes (river, fire, motel...), 3 HARD arcs, the Dragon Graveyard | `steps` and `arcs` |
| G. Acts 4 to 33 | 30 | One painting per act, as a fallback for any chapter in that act | `acts` |

All of it comes to about 250 images, or about 4 hours of Codex.

## Suggested order
1. **A, B and C** (about 44): the parts every player sees in their first hours.
2. **F** (about 22): the stories added in v27.
3. **E** (68): personal arcs, most played first.
4. **G** (30): act fallbacks, so nothing still shows only a place painting.
5. **D** (90): endings last, because few players reach them yet.

## Questions for the owner
- Which groups do you want, and in what order?
- One image per arc, or more than one for the longest arcs? Fate has 36 chapters, and Pebble has 17.
- Should endings get a painting each, or one shared image per beginning?
- Can any player character appear in these scenes? So far they are only ever seen from behind, because every player looks different.

## Decided (2026-12-18)
- The owner chose groups A, B and C first: 44 scenes in `jobs_v27b.json` (built by `gen_v27b.py`), painted by `gen_v27b.ps1` into `out/steps/<chapter id>.png`. The run starts automatically when the item run (`gen_v27.ps1`) finishes.
- Chapter ids: `ar_wake`, `wv_wake`, the 26 `hz_<hybrid>_wake`; the landmarks `crossroads`, `throne_gate`, `throne_interior`, `throne_revelation`, `throne_deliberation`, `council_assembly`, `council_formation`, `abyss_signal`, `eastern_valley_explore`, `archive_entrance`, `northern_arrival`, `ninth_thread_activation`; the crossroads `cx_winds`, `cx_throne`, `cx_formation`, `cx_xian`.
- They are wired through `XianArt.STEPS` like the prologue scenes. Still open: groups D to G, and the three questions above.
