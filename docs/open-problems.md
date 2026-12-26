# Open Problems

With memory corruption, thread/FPU/D-cache races, cross-course carryover, object-slot recycling, interior `floor == NULL`, non-BLJ bottom-zone air-step rise, and `ACT_DIVE` wall-bonk sign-flips closed, **two exact software mechanisms** remain open in unmodified *Super Mario 64* (JP) `LEVEL_TTC`. Neither matches the observable constraints of the 2013 clip (`data/vod_constraints.json`), but neither has been formally proved unreachable from power-on across all possible controller histories.

---

## Open Problem #1: Controller-Only Entry Into Rising-Platform BLJ Runaway

### What Is Already Proved / Reproduced
- In `VERSION_JP`, `ACT_LONG_JUMP` multiplies `forwardVel *= 1.5f` with no negative cap.
- `proofs/smt2/V2_blj_26iter_triggers_t1_08_s16_upwarp.smt2` (`sat`) shows 26 BLJs + `ACT_JUMP` trigger a same-frame `(s16)` coordinate wraparound upwarp >= `+3000.0f`.
- In unmodified SM64 (JP), placed outward speeds on rising platforms lock onto the OOB `floor == NULL` backstop and explode:
  - **Slot 69 (Lower Elevator, Fast clock, `(-1524, -1434, 1129)`, `yaw = 14336`):** `F0 = -1,900` hits the outer octagon wall (`X = -2080`) and stops dead; **`F0 = -2,000`** lands quarter-step 1 at `X = -2024` (missing the wall by `6` units) and quarter-step 2 at `X = -2524 < -2254` (OOB), locking in place and exploding to **`|F| = 2,948,842.0`** in 19 jumps.
  - **Slot 68 (Upper Elevator, Fast clock, `(-1179, 465, 1413)`, `yaw = 14336`):** `F0 = -2,000` stops at `4,490.6`; **`F0 = -3,000`** explodes to **`|F| = 4,361,484,800.0`** in 35 jumps.
  - **Slot 116 (Top Thwomp, Stopped clock, `(1919, 6191, 1919)`):** **`F0 = -4,000`** reaches **`|F| = 1,751,239.0`** in 29 frames and executes a live `(s16)` wraparound upwarp.

### The Exact Geometric Gap
- From normal landings (`|F0| <= 32`) facing **inward** into the shaft, controller-only chains reach **`|F| = 4,544`–`5,091.5`** (well above the `-2,000` threshold), but Mario is facing away from OOB.
- From normal landings facing **outward** into the OOB yaw cone (`[8192..34816]`), the ~300-unit platform width limits speed buildup to **`|F| = 1,117.2`** before hitting the outer octagon wall.
- During `ACT_LONG_JUMP` and `ACT_LONG_JUMP_LAND`, stick input cannot freely rotate `faceAngle[1]` to redirect inward speed outward without losing speed.

### Question to Settle
Can a 100% controller-only sequence from a normal landing in `LEVEL_TTC` reach `forwardVel <= -2,000` on Slot 69 (or `<= -3,000` on Slot 68, or `<= -4,000` on Slot 116) while aligned into the outward OOB cone — either via a speed-preserving yaw redirection, a multi-platform handoff, or another dynamic-object phase — OR can the outward-cone reachable velocity set be formally bounded strictly above `-2,000`?

---

## Open Problem #2: Combining `align_with_floor` Height Desync With Next-Frame `floor == NULL`

### What Is Already Proved / Reproduced
- `perform_ground_step` copies `m->pos` to `m->marioObj->header.gfx.pos` before returning `GROUND_STEP_HIT_WALL` / `GROUND_STEP_NONE` under a low moving ceiling. Immediately afterward, `act_crawling` (missing `break` fallthrough) and `common_slide_action` call `align_with_floor(m)`, setting `m->pos[1] = m->floorHeight` **without** updating `header.gfx.pos[1]`.
- Controller-only splits on unmodified SM64 (JP) reach **`4,976`** from TTC spawn (Random clock), **`7,714.14`** near bottom spinner Slot 46 (Slow clock, at `z = 2218.33`), and **`8,647`** from a standing start (Slow clock).
- To convert that split into an upward teleport via `0x802538BC` (`vec3f_copy(m->pos, m->marioObj->header.gfx.pos)`), `find_floor(m->pos)` must return `NULL` on the **immediately following frame** before `header.gfx.pos` resyncs.
- By `proofs/smt2/P1`–`P4`, `find_floor` is strictly non-NULL everywhere inside `(-2253, +2254)^2` for `y >= -8269.0f`.
- However, `9` `macro_ttc_push_block` instances (`data/geometry_and_objects.json`, IDs `17, 21–28`) extend `237` units past `|z| = 2254` (to `|z| = 2489..2490`) and produce millions of live controller-only `floor == NULL` events when retracting into OOB.

### The Exact Geometric Gap
- Both halves occur easily on their own (`|G_y - P_y|` up to `8,647`, and `5.9M+` live `floor == NULL` events on the OOB push blocks across completed + ongoing campaigns).
- Across `176.8M+` targeted frames (`57.78M` completed + `119.07M` ongoing frontier), `0` runs have produced both a large `align_with_floor` split (`>= 500`) and a next-frame `floor == NULL` (either by crossing `|x| >= 2254` / `|z| >= 2254` or dropping below `y = -8269`).

### Question to Settle
Does there exist a controller-only sequence on a moving clock (`Slow`, `Fast`, or `Random`) that triggers `align_with_floor` with `header.gfx.pos[1] - m->pos[1] >= 500` on frame `t` and lands outside `(-2253, +2254)^2` (or below `y = -8269`) with `find_floor == NULL` on frame `t + 1` (e.g., via an OOB-penetrating push block or corner exit), OR can the set of ceiling-pinch geometries be formally proved disjoint from all 1-frame-reachable OOB states?
