# X-Gloves Phase 4 plan: M1/M2 strings + air combat (started 2026-11-21, BUILT in place v478 - see Obsidian Weapons/X-Gloves "Combat strings + air combat")

Overhaul items 17, 24, 25 and 26. The design comes from X-GLOVES_MOVESET_V4.md (Combat strings) and the scythe's proven system (Obsidian Weapons/Scythe combat kit).

## What exists now (EmberGauntletsServer.server.luau)
- `ABIL.M1`: cycles `Motion.M1_STRING` (Jab/Cross/Hook/Uppercut/Straight) with COMBO_RESET 1.2. The `strike()` helper does a lunge (Dash "string", which only fires if the player holds forward), timed box hits, damage, knock, and FX "Move"/"Hit".
- `ABIL.M2`: FlamePunch only (shift-lock is gated on the client).
- `knock`, `stun`, `damage` and `hyperLock` (awakened lock-on) are all in place.
- There is no launcher, no air string and no slam yet.

## To build (copy the scythe's juggle model)
1. **M1, 5 hits.** Hit 4 branches on input: holding Space = launcher (Rising Fist), holding S = knockback ender.
2. **M2 (shift-lock):** a heavy 3-hit fire-palm string (palm strike, double palm, Flame Punch finisher).
3. **M1+M2 within 0.09 s = Ascension-style launcher.** The target is carried 4.2 studs in front and 0.6 up while you rise:
   - NPCs: the server carries them with an AlignPosition;
   - players: their own client carries them, reading the attrs `XGJuggleBy` / `XGJuggleUntil`;
   - each air hit extends the hold by 1.2 s.
4. **Air M1:** a 4-hit air string. Air M2 = slam with a floor bounce (once per combo) and a 1.2 s stun.
5. **Tekken rules:**
   - hitstun on every hit, and hitstop (0.065 s light / 0.1 s heavy, via the GameFeel module);
   - air gravity scaling: each air hit lifts the target a little less, and the combo ends after about 6 air hits;
   - wall splat when knocked into a wall;
   - recovery frames on whiffs;
   - the existing input buffer.
6. **VFX, kept light (item 17):** a small fist flash + one fire streak per punch; one fire burst on finishers only. No rings or stacks.
7. **Poses:** add XGlovesMotion keys for RisingFist, the air jab/hook/axe, and SlamDown (the format is in ember-gauntlets memory).
8. **Test:** on the R6 dummy `tyrengramm1`. The anchored Test Dummy can't be launched.
