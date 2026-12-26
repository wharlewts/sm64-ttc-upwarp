# Methodology: Proved vs. Refuted vs. Searched vs. Open

The goal of this dataset is to maintain a strict **4-pillar epistemic separation** between:
1. **Demonstrated software behavior** (constructively reproduced in unmodified SM64 JP ROM),
2. **Mathematical impossibility results** (machine-checked SMT-LIB 2.6 `UNSAT` proofs and exact exhaustive enumerations with explicit scope hypotheses),
3. **Empirical search bounds** (large-scale ROM-gated searches that establish convergence/saturation ceilings without claiming universal impossibility), and
4. **Speculative / inferential hardware causation** (probabilistic fault-class ranking under missing 2013 ground truth).

## Target Binary

All binary addresses, geometry counts, SMT models, and empirical frame counts target unmodified *Super Mario 64* (JP) (`MD5 85d61f5525af708c9f1e84dce6dc10e9`, matching ELF `SHA-256 f4fc74fdd9cbe91f8c9d5e2044416293d2f6aa836d06954e7adbb26faf9e58a8`). All floating-point SMT models use exact IEEE-754 binary32 round-to-nearest-even (`RNE`) with VR4300i `FCSR.FS = 1` flush-to-zero on subnormal inputs and outputs.

## What Formal Invariants Prove (and Do Not Prove)

1. **Memory safety (`data/memory_and_binary_audit.json`):** Every one of the `37,419` store instructions in the JP binary was classified against the protected target set `P_FULL` (`gMarioStates[0]`, `gMarioObject`, `gMarioPlatform`, `.main .text`, `.engine .text`, and all 5 thread stacks; `545` dynamic-pointer stores closed by source/alias audit), alongside a two-hop blast-radius audit of 12 OOB buffers, cross-course RAM closure (`C4`), and an exact Bron-Kerbosch + live JP surface-pool ceiling (`1,324 / 2,300` surfaces, `3,948 / 7,000` nodes). Result: zero corruption or pool-overflow paths reach `P_FULL` during `LEVEL_TTC`.
2. **Threads, lazy FPU, D-cache, and data races (`data/memory_and_binary_audit.json`):** Binary verification of `__osException` / `__osDispatchThread` / `handle_CpU` confirms symmetric 64-bit GPR and 32-FPR save/restore (`Status.FR == 0`). Early-libultra unmasked `CTC1` (`0x80326EAC`) traps immediately to `panic` on runnable threads. All 33 real unsynchronized audio/GFX data races are provably disjoint from Mario and `gObjectPool` (formally); `458 / 458` live preemption-jitter PCs showed zero corruptions of D-cache line `484` (`0x00339E40`, empirically).
3. **Carryover and object recycling (`data/memory_and_binary_audit.json`):** Although `VERSION_JP` omits `clear_mario_platform()`, Castle Area 2's static TTC painting floor clears `gMarioPlatform = NULL` across 74–77 transition frames before TTC Frame 1 (live positive-controlled on TTC exit). Zero `OBJ_LIST_SURFACE` objects spawn dynamically in TTC, breakable boxes drop collision 9 frames before unloading (Blue Coin Switch `>= 2` frames), and a full 4 MiB RDRAM cross-course diff found `0` `pos[1]` carryover vectors.
4. **Static floor coverage (`proofs/smt2/P1`–`P5`):** Both static `SURFACE_DEATH_PLANE` triangles cover all `20,304,036` `s16` points in `[-2252, +2253]^2` (continuous `f32` truncation box `(-2253, +2254)^2`) for all `y >= -8269.0f`.
5. **Non-BLJ vertical velocity, air step, and single-frame rise (`proofs/smt2/V5`–`V8b`, `C8`):** For standard non-warp steps (excluding graphics-to-physics `header.gfx.pos → m->pos` copies at `0x802538C4` and `0x8025F814`), single-frame `dy >= +1000.0f` is `UNSAT` (`C8`). Note `V5` assumes `forwardVel >= -48.0f` whereas backward sliding reaches `-107.6f` (the `vel[1] in [-75, +95]` conclusion still holds).
6. **Crack #1 geometric & `oCollisionDistance` closures (`C1`, `C3`, `C6`, `C7`, `C10` v2):** `C10` v2 proves every non-rising grounded ceiling-pin launch inside TTC's global convex-hull diameter (`7,043.49u` + `533.05u` max wall push, even through jump `k+1` and 1-frame Pedro-spot jump `k+2`, `|fv| <= 68,189.0f`) cannot wrap `(s16)` on `q0` or `ACT_JUMP` Y. `C1` and `C6` bound unobstructed `q0` handoffs under `oCollisionDistance` for Slots 68 and 116 (`C3`, `C7` are conditional arithmetic theorems).
7. **Single-bit-flip uniqueness (`C9a`, `C9b`):** Proves in `QF_BVFP` that bit 24 (`0x01000000`) of JP `0x80339E40` is the unique single bit out of all 32 matching the 2013 2-wedge `-2487` middle-hand landing band.

## Adversarial Refutations & Retractions

Every assumption was actively attacked against the real ROM. Eight earlier overstated claims were refuted or corrected and are permanently logged in `data/claims_ledger.json` (`R1`–`R8`):

- Retracted simplified-kernel frame counts that lacked full dynamic-object parity (`R1`).
- Refuted unconditional `|header.gfx.pos[1] - m->pos[1]|` bounds via live `align_with_floor` witnesses up to `8,647` (`R2`).
- Refuted unconditional `vel[1] in [-75, +100]` via uncapped JP backwards BLJ speed (`R3`).
- Corrected TTC static triangle counts (`1,150`), split `INV-07` into 3 disjoint audio intervals, and corrected `sSampleDmas` size (`R4`).
- Refuted sub-frame `floorHeight` freshness (`F1`, `F2`) while bounding net 1-frame snap via `F3` (`R5`).
- Corrected butt-slide speed-capping timing and inward-stepped NW wall probe artifact (`R6`).
- Retracted draft proof `C2` after live JP refutation via static `tri #641` (`y = -1453.0`, `377.24u < 400u` from Slot 69) (`R7`).
- Retracted draft proof `C5` after live JP refutation via low-ceiling `GROUND_STEP_HIT_WALL_STOP_QSTEPS` allowing `align_with_floor` splits up to `-10,471.2u` controller-only (`R8`).

## What Empirical Searches Show (and Do Not Show)

Empirical searches in `data/search_campaigns.json` cover **`1,010,751,360,823` (`1.01T`) completed frames** across unmodified SM64 (JP) CPU runs (`173.6B` exact-ROM frames) and ROM-gated GPU evolutionary funnel runs (`837.1B` frames, with all `21,188` unique elites confirmed bit-exact in unmodified SM64 JP ROM and `59/59` standable collidable dynamic objects covered). Zero controller-only upwarps across `1.01T` frames establishes an extreme empirical saturation ceiling (not an i.i.d. binomial `3/N` bound and **never a formal impossibility proof**). Any mechanism without an `UNSAT` proof remains marked `open` or `searched`.
