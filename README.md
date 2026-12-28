<p align="center">
  <img src="assets/ttc-upwarp-logo.png" alt="TTC Upwarp Dataset" width="680">
</p>

# sm64-ttc-upwarp

This repo is a pure-data archive of our formal proofs, counterexamples, binary audit numbers, and empirical search results on the *Super Mario 64* (JP) Tick Tock Clock upwarp.

There is no emulator code, search harness, copyrighted ROM data, or game source code in here. Everything is plain JSON (with JSON Schema Draft 2020-12 files in `schemas/`) and **32 standalone SMT-LIB 2.6 proofs** in `proofs/smt2/` so anyone can verify every number or investigate the remaining open questions with whatever solver or emulator they choose.

## Strict 4-Pillar Summary

1. **Demonstrated Software Behavior (Unmodified SM64 JP ROM):**
   - Flipping single bit 24 (`XOR 0x01000000`, `1 → 0`) of `gMarioStates[0].pos[1]` (`0x80339E40`: `0xC5837800` → `0xC4837800`, `+3,155.25` units) reproduces an alive landing on `y = -2487.0` with 2 wedges of fall damage.
   - Across the entire SM64 (JP) ROM binary, there are **exactly two** direct `header.gfx.pos → m->pos` copy sites: `update_mario_geometry_inputs()` (`0x802538C4`, `floor == NULL`) and `act_grabbed()` (`0x8025F814`). On Heave-Ho (`0x802B13B4`), `case 1` preserves `header.gfx.pos`, enabling a live placed interior upwarp up to `+5,169.0u` in TTC (geometrically blocked for controller-only `align_with_floor` entry inside Heave-Ho's `1,263.9u` reach) and a 100% controller-only `+152.1u` water-to-air interior upwarp in WDW via `update_water_pitch`.
   - Rotating/tilting dynamic objects (`bhvTTCRotatingSolid`, `bhvTTCSpinner`, `bhvTTCPendulum`, `bhvTTMRollingLog`) produce 100% controller-only self-ceiling `align_with_floor` zero-damage live-floor teleports (including 182 frames from TTC spawn `-445.8u` on Slot 47, `-10,471.2u` top-to-bottom on Slot 7, and `-2,497.3u` on TTM Slot 88).
2. **Mathematical Impossibility Results (Machine-Checked `UNSAT` & Exhaustive Enumerations):**
   - **32 standalone SMT-LIB 2.6 proofs** (`20 UNSAT`, `12 SAT` controls/witnesses, all vacuity-checked in Z3 4.13.3): interior static death-plane coverage (`P1`–`P5`, `20,304,036` `s16` points), sub-frame floor snap (`F1`–`F3`), scoped `G_y - P_y` sync (`G1`–`G3c`), non-BLJ velocity/air-step/1f-rise ceilings (`V1`–`V8b`, `C8`), cross-course RAM disjointness (`C4`), Slot 68/116 `oCollisionDistance` handoff bounds (`C1`, `C6`), conditional wrap bounds (`C3`, `C7`), global non-rising TTC diameter ceiling-pin wrap bound (`C10` v2, `|fv| ≤ 68,189.0f`), and exact JP `0x80339E40` single-bit-24 uniqueness (`C9a`, `C9b`).
   - Exact Bron-Kerbosch + live JP surface-pool ceiling (`1,324 / 2,300` surfaces, `3,948 / 7,000` nodes), `37,419`-store / `72`-DMA / `12`-OOB-buffer closure (with `545` dynamic-pointer stores source-audited), `gMarioPlatform` TTC entry/interior closure, and exhaustive `196,304`-class VI-475 & `19,046,400`-bit all-RAM single-bit flip sweeps.
3. **Empirical Search Bounds (Not Mathematical Impossibility):**
   - **`1,010,751,360,823` (`1.0108 TRILLION`) completed cumulative frames** across all 4 TTC clocks (`18` completed campaigns; **`21,188 / 21,188`** unique GPU elites confirmed bit-exact in unmodified SM64 JP ROM; **`59 / 59` (`100%`)** standable collidable dynamic objects covered) → **`0` confirmed controller-only upwarps**.
   - Peak normal-landing (`|f0| ≤ 32`) unmodified-ROM speeds: **`10,905.5`** (Clock 2 Slot 42 vs `10,977` ray cap), **`6,178.01`** (Clock 0 Slot 6), **`6,056.98`** (Clock 1 Slot 6), **`6,017.5`** (Clock 3 Slot 30).
   - **Slot 8 → Slot 68 real-culled cross-shaft handoff:** Reached **`2,880.45`** (Clock 0) and **`2,864.70`** (Clock 2) under true `oCollisionDistance = 400.0f`, but on Fast Clock 1 (`+10 u/f`), `lcm(96, 120) = 480` phase-locks Slot 8 and Slot 68 leaving a `21.6u` vertical gap (forcing `ACT_LEDGE_GRAB` at `-1,189.37`).
   - Two software cracks (`docs/open-problems.md`) remain formally open for arbitrary-horizon controller sequences (both empirically zero-hit and incompatible with the 2013 clip in `data/vod_constraints.json`). All eight retractions/corrections (`R1`–`R8`) are logged permanently in `data/claims_ledger.json`.
4. **Speculative / Inferential Hardware Causation:**
   - Because no original `.m64` or RAM dump survives from the 2013 recording, physical causation is strictly inferential rather than deductively proved. Intermittent RDRAM variable retention time (VRT) / `+3.3V` rail droop (`1 → 0` polarity) and VR4300i D-cache line 484 6T SRAM SEU rank ahead of external RDRAM sea-level cosmic-ray SEU.

## Slot 46 replay checkpoints

Two fixed signed-byte P1 TAS replays reached the bottom spinner from power-on with an erased save in both RattleN64 and Mupen64Plus. The stopped-clock movie held Y = −4207 for 50 observed polls. The slow-clock movie maintained spinner contact for 22 polls. **Neither movie reproduced the upwarp.** Retail controller feasibility remains unverified.

See [checkpoint data](data/replay_checkpoints.json) and [measurement, attribution and limits](docs/data-format.md#jp-power-on-replay-checkpoints). The replay counts are separate from campaign frame totals.

## Verify the 32 SMT-LIB 2.6 proofs

You can check every `.smt2` file against `proofs/smt2/EXPECTED_RESULTS.json` using `z3`, `bitwuzla`, or `cvc5`:

```bash
for f in proofs/smt2/*.smt2; do
  printf "%-58s " "$(basename "$f")"
  z3 "$f"
done
```

## What is in this repo

- `proofs/smt2/` — **32** standalone SMT-LIB 2.6 (`QF_BV` / `QF_BVFP`) proofs and `EXPECTED_RESULTS.json`.
- `schemas/` — JSON Schema Draft 2020-12 definitions for claims, counterexamples, search campaigns, replay checkpoints, and proof entries.
- `data/` — Normalized JSON datasets (`target_rom.json`, `claims_ledger.json`, `counterexamples.json`, `search_campaigns.json`, `blj_runaway_thresholds.json`, `memory_and_binary_audit.json`, `geometry_and_objects.json`, `vod_constraints.json`, `replay_checkpoints.json`).
- `docs/` — Format guide (`docs/data-format.md`), methodology (`docs/methodology.md`), and open problems (`docs/open-problems.md`).

## License

MIT (`LICENSE`). No copyrighted game code, ROM bytes, or Nintendo assets are included.
