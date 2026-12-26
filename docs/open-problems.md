# Open Problems

With memory corruption, surface/object-pool overflow, thread/FPU/D-cache races, cross-course carryover, object-slot recycling, interior `floor == NULL`, non-BLJ standard-step vertical rise, `ACT_DIVE` wall-bonk sign-flips, and non-rising ceiling-pin `(s16)` wraparound (`C10` v2) closed, **two exact software mechanisms** remain formally open for arbitrary-horizon controller histories in unmodified *Super Mario 64* (JP) `LEVEL_TTC`. Neither matches the observable constraints of the 2013 clip (`data/vod_constraints.json`), and both have **`0` confirmed controller-only upwarps** across **`1,010,751,360,823` (`1.01T`)** completed cumulative frames.

---

## Open Problem #1: Controller-Only Entry Into Rising/Swinging-Platform BLJ Runaway

### What Is Already Proved / Reproduced
- In `VERSION_JP`, `ACT_LONG_JUMP` multiplies `forwardVel *= 1.5f` with no negative cap.
- `platform_displacement.c:122-123` never adds `oVelY` to Mario's Y coordinate, so any surface rising `> +7.5 u/f` satisfies `ny <= m->floorHeight` on an OOB quarter-step 0 (`AIR_STEP_LANDED`).
- **Complete inventory of all 8 OOB-surviving TTC objects (live-verified in unmodified SM64 JP):**
  - **4 unbounded runaway objects:**
    - **Slot 69 (`bhvTTCElevator`, Fast clock, `oCollisionDistance = 400.0f`):** true `F_min = 850` (`pb=1`) / `1,325` (`pb=0`) → peaks `> 2.95M`.
    - **Slot 68 (`bhvTTCElevator`, Fast clock, `oCollisionDistance = 400.0f`):** true `F_min = 1,175` (`pb=1`) / `1,650` (`pb=0`) → peaks `12.97B`.
    - **Slot 116 (`bhvThwomp`, all 4 clocks, `oCollisionDistance = 1000.0f`):** true `F_min = 2,075` (`pb=1`) / `2,300` (`pb=0`) → live `(s16)` wraparound upwarp at `-4,000`.
    - **Slot 36 (`bhvTTCPitBlock`, Clocks 0/1/2, `oCollisionDistance = 350.0f`):** true `F_min = 2,800` (`pb=1`) / `3,200` (`pb=0`) → live `5.91M` (Slow) / `1.84M` (Fast).
  - **4 multi-jump OOB multipliers:** **Pendulums Slots 8–11 (`bhvTTCPendulum`, Clocks 0/1/2, `oCollisionDistance = 1500.0f`):** sustain 4–5 consecutive OOB `1.5×/f` BLJs (`F_min = 2,000`; live witness `-8,000 → -60,738.8`).
- **Non-rising ceiling-pins are formally closed below `(s16)` wraparound (`C10` v2, `unsat`):** TTC's global convex-hull diameter (`7,043.49u` + `533.05u` max wall push) bounds every surviving non-rising ceiling-pin below `30,306.16`, and even allowing jump `k+1` (`45,459.24`) and a 1-frame Pedro-spot jump `k+2` (`68,189.0`) cannot reach `±32,768` on `q0` or `ACT_JUMP` Y.

### The Exact Geometric Gap
- Normal-landing (`|f0| ≤ 32`) unmodified-ROM records across `1.01T` frames (covering `59/59` collidable dynamic objects): **`10,905.5`** (Clock 2 Slot 42 vs `10,977` ray cap), **`6,178.01`** (Clock 0 Slot 6), **`6,056.98`** (Clock 1 Slot 6), **`6,017.5`** (Clock 3 Slot 30).
- **Nearest miss (`Slot 8 → Slot 68`):** `Slot 8` Pendulum *does* execute a genuine unmodified-ROM cross-shaft handoff onto `Slot 68` under real `oCollisionDistance = 400.0f` (`2,880.45` Slow, `2,864.70` Random, including `2,326.29` strictly inside Slot 68's runaway speed band). However, on Fast Clock 1 (`+10 u/f`), `Slot 8` (period `96f`) and `Slot 68` (period `120f`) are phase-locked modulo `lcm(96, 120) = 480`, leaving Slot 68 `21.6u` above Mario's landing ceiling (forcing `ACT_LEDGE_GRAB` at `-1,189.37`).
- `{ACT_LONG_JUMP ↔ ACT_LONG_JUMP_LAND}` is a closed automaton (`act_crouch_slide` requires strictly positive `forwardVel > +10.0f`), preventing wall-kicks or `ACT_WALKING` steering from bridging back into BLJ.

### Question to Settle
Can any arbitrary-horizon controller-only multi-hop sequence ignite any of the 8 OOB-surviving objects (or break the `lcm(96, 120) = 480` Clock-1 phase lock between Slot 8 and Slot 68), OR can all 8 objects be formally closed by machine-checked multi-frame reachability proofs?

---

## Open Problem #2: Converting an `align_with_floor` Height Split Into an Upward Teleport

Binary audit of the entire SM64 (JP) ROM confirms **exactly two** direct `header.gfx.pos → m->pos` copy consumers exist, splitting Crack #2 into two distinct sub-problems:

### #2A — `align_with_floor` + Next-Frame `floor == NULL` (`0x802538C4`)
- Under a low ceiling (`nextPos[1] + 160 >= ceilHeight`), `perform_ground_quarter_step` returns `GROUND_STEP_HIT_WALL_STOP_QSTEPS` rather than `LEFT_GROUND`, allowing `act_crawling` and `common_slide_action` to call `align_with_floor(m)` without updating `header.gfx.pos[1]`. (Draft proof `C5` was retracted as `R8`.)
- Controller-only splits on rotating/tilting TTC objects reach up to `-10,471.2u` (`GAP = +10,458.2`, live floor, 0 damage on Slot 7) and `-12,561.0u` (`Slot 44`), while `9` `macro_ttc_push_block` objects extend `237u` past `|z| = 2254` into OOB.
- Across `>10B` targeted Crack #2 frames, `0` runs have combined an `align_with_floor` split (`>= 500`) with a next-frame `floor == NULL`. Formally proving 3D mesh disjointness between all low-ceiling pinch sites and 1-frame-reachable OOB states remains open.

### #2B — `align_with_floor` + Heave-Ho `ACT_GRABBED` (`0x8025F814`, Non-BLJ / Non-OOB)
- `act_grabbed()` unconditionally executes `vec3f_copy(m->pos, m->marioObj->header.gfx.pos)` when `bhvHeaveHo` (TTC Slot 78) throws Mario, preserving prior `header.gfx.pos` via an empty `case 1:` in `bhvHeaveHoThrowMario` (`0x802B13B4`).
- Live-verified placed interior upwarp in TTC: **`+5,169.0u`** single-frame (`-19 → +5,150`) with zero BLJ and zero `floor == NULL`.
- **Controller-only reachability in TTC & WDW:** Geometrically blocked for `align_with_floor` (TTC Heave-Ho's absolute theoretical reach including `10u/f` turn overshoot + `157u` combined hitbox is `1,263.9u`; `0` static `[ceil-160, ceil]` overhangs and `0` dynamic gaps exist inside the disc, and `Slot 50` Spinner lies `≥ 1,455.0u` away). Outside TTC, WDW's `update_water_pitch` (`+60u`) + swimming Heave-Ho grab *is* 100% controller-only reachable (`+152.1u` live). Neither applies to the 2013 bottom-zone TTC clip.
