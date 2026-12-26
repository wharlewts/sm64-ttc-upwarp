# Methodology: Proved vs. Refuted vs. Searched vs. Open

The goal of this dataset is to keep a strict line between what is formally proved, what was refuted by live counterexamples, what has been empirically searched on unmodified SM64 (JP), and what remains open.

## Target Binary

All binary addresses, geometry counts, SMT models, and empirical frame counts target unmodified *Super Mario 64* (JP) (`MD5 85d61f5525af708c9f1e84dce6dc10e9`, matching ELF `SHA-256 f4fc74fdd9cbe91f8c9d5e2044416293d2f6aa836d06954e7adbb26faf9e58a8`). All floating-point SMT models use exact IEEE-754 binary32 round-to-nearest-even (`RNE`) with VR4300i `FCSR.FS = 1` flush-to-zero on subnormal inputs and outputs.

## What Formal Invariants Prove (and Do Not Prove)

1. **Memory safety (`data/memory_and_binary_audit.json`):** Every one of the `37,419` store instructions in the JP binary was classified against the protected target set `P_FULL` (`gMarioStates[0]`, `gMarioObject`, `gMarioPlatform`, `.main .text`, `.engine .text`, and all 5 thread stacks), alongside a two-hop blast-radius audit of 12 OOB buffers and an exhaustive audit of writers to `Object + 0x24` (`header.gfx.pos[1]`). Result: zero single-hop or two-hop corruption paths reach `P_FULL` or `gMarioObject->header.gfx.pos[1]` during `LEVEL_TTC`.
2. **Threads, lazy FPU, D-cache, and data races (`data/memory_and_binary_audit.json`):** Binary verification of `__osException` / `__osDispatchThread` / `handle_CpU` confirms symmetric 64-bit GPR and 32-FPR save/restore (`Status.FR == 0`). Early-libultra unmasked `CTC1` (`0x80326EAC`) is present in JP but cannot fire spuriously on runnable threads because `Cause.V`/`Cause.E` trap immediately to `panic`. All 33 real unsynchronized audio/GFX data races are provably disjoint from Mario and `gObjectPool`, and `458 / 458` live VR4300i preemption-jitter PCs showed zero corruptions of D-cache line `484` (`0x00339E40`).
3. **Carryover and object recycling (`data/memory_and_binary_audit.json`):** Although `VERSION_JP` omits `clear_mario_platform()`, Castle Area 2's static TTC painting floor runs 74 consecutive frames of `update_mario_platform()` before TTC loads, forcing `gMarioPlatform = NULL` from any power-on input history. Zero `OBJ_LIST_SURFACE` objects spawn dynamically in TTC after `load_area()`, and breakable boxes drop collision 1–7 frames before freeing their pool slots.
4. **Static floor coverage (`proofs/smt2/P1`–`P5`):** Both static `SURFACE_DEATH_PLANE` triangles cover all `20,304,036` `s16` points in `[-2252, +2253]^2` (continuous `f32` truncation box `(-2253, +2254)^2`) for all `y >= -8269.0f`. Thus the `find_floor == NULL` fallback at `0x802538BC` cannot trigger anywhere inside the interior shaft above `-8269.0f`.
5. **Non-BLJ vertical velocity and air step (`proofs/smt2/V5`–`V8b`):** Assuming `forwardVel >= -48.0f` and `floor != NULL`, `vel[1]` stays in `[-75, +95]` across TTC (`[-75, +69]` in the bottom zone) and 1-frame `perform_air_step` rise is strictly `< +287.0f` (`< +274.0f` in the bottom zone).
6. **Explicit scope limits of `G1`–`G3c`:** Proofs `G1`–`G3c` bound `|header.gfx.pos[1] - m->pos[1]|` only for `ACT_GROUND_POUND`, `ACT_GRABBED`, and `ACT_AIR_HIT_WALL`. They explicitly exclude `align_with_floor(m)`, which breaks unconditional sync on moving clocks and is recorded separately as a live refutation.

## Adversarial Refutations & Retractions

Every assumption was actively attacked against the real ROM. Six earlier overstated claims were refuted or corrected and are permanently logged in `data/claims_ledger.json` (`R1`–`R6`) so future work does not repeat them:

- Retracted simplified-kernel frame counts that lacked full dynamic-object parity (`R1`).
- Refuted unconditional `|header.gfx.pos[1] - m->pos[1]|` bounds via live `align_with_floor` witnesses up to `8,647` (`R2`).
- Refuted unconditional `vel[1] in [-75, +100]` via uncapped JP backwards BLJ speed (`R3`).
- Corrected TTC static triangle counts (`1,150`, not `~200`), split `INV-07` into 3 disjoint audio intervals, and corrected `sSampleDmas` size to `96 x 0x10` (`R4`).
- Refuted sub-frame `floorHeight` freshness (`F1`, `F2`) while bounding net 1-frame snap via `F3` (`R5`).
- Corrected butt-slide speed-capping timing and proved the earlier `548,042` wall-miss count was an artifact of probing behind TTC's inward-stepped NW wall (`R6`).

## What Empirical Searches Show (and Do Not Show)

Empirical searches in `data/search_campaigns.json` execute unmodified SM64 (JP) logic bit-exact across hundreds of millions of game frames. Finding zero hits across `556.8M` completed frames (plus `267.6M` ongoing frontier frames) provides strong negative evidence for the targeted state subspaces, especially along the 2013 clip conditions, but **never constitutes a formal impossibility proof**. Any mechanism without an `UNSAT` proof remains marked `open` or `searched`.
