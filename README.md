<p align="center">
  <img src="assets/ttc-upwarp-logo.png" alt="TTC Upwarp Dataset" width="680">
</p>

# sm64-ttc-upwarp

This repo is a pure-data archive of our formal proofs, counterexamples, binary audit numbers, and empirical search results on the *Super Mario 64* (JP) Tick Tock Clock upwarp.

There is no emulator code, search harness, copyrighted ROM data, or game source code in here. Everything is plain JSON (with JSON Schema Draft 2020-12 files in `schemas/`) and standalone SMT-LIB 2.6 proofs in `proofs/smt2/` so anyone can check the numbers or pick up the two remaining open questions with whatever solver or emulator they want.

## Where things stand

A single bit-24 flip on `gMarioStates[0].pos[1]` (`0x80339E40`: `0xC5837800` to `0xC4837800`, `+3,155.25` units) is sufficient and lands Mario alive on `y = -2487.0` with 2 wedges of damage in unmodified SM64 (JP).

On the software necessity side, we closed memory corruption (`37,419` stores + 12 OOB buffers), libultra thread preemption / lazy FPU / D-cache line 484 races (`458/458` preemption PCs + 33 audio/GFX races), cross-course carryover (`VERSION_JP` `gMarioPlatform` + all 60 `MarioState` fields), object-slot recycling, interior death-plane floor coverage (`20,304,036` `s16` points + SMT), bottom-zone wall enclosure (`0/1,800` radial escapes), non-BLJ bottom-zone air-step rise (`< +274.0`), and `ACT_DIVE` wall-bonk sign-flips (`-15,000` to `+18,357.62`, trapped in `ACT_BACKWARD_AIR_KB`).

We also refuted three earlier assumptions on the real ROM and logged all six retractions/corrections in `data/claims_ledger.json` so nobody wastes time repeating them.

That leaves **two open software cracks** (`docs/open-problems.md`) that have zero controller-only hits across `556.8M` completed bit-exact ROM frames (plus `267.6M` ongoing frontier frames), but are still empirically searched rather than formally proved impossible:

1. **Rising-platform BLJ runaway into OOB (`data/blj_runaway_thresholds.json`):** Placed speeds hit a sharp runaway cliff on Slot 69 (`F0 = -2,000` -> `2.95M`), Slot 68 (`F0 = -3,000` -> `4.36B`), and Thwomp Slot 116 (`F0 = -4,000` -> `1.75M` + live wraparound upwarp). Normal landings reached `5,091.5` facing inward and `1,117.2` facing outward into the OOB cone, with `0` runaways so far.
2. **`align_with_floor` height split + next-frame `floor == NULL` (`data/counterexamples.json`):** Controller-only inputs on moving clocks split `|header.gfx.pos[1] - m->pos[1]|` up to `8,647`, and 9 `macro_ttc_push_block` objects extend `237` units past `|z| = 2254` into OOB. Turning that into an upwarp requires hitting `floor == NULL` on the very next frame; `0` runs have combined both halves so far.

Neither open crack fits the 2013 clip (`data/vod_constraints.json`: standing/diving on bottom yellow spinner Slot 46, Slow or Stopped clock, `health < 8`, `61.85M` frames searched with `0` `floor == NULL` hits and `0` upwarps).

## Verify the 23 SMT-LIB 2.6 proofs

You can check every `.smt2` file against `proofs/smt2/EXPECTED_RESULTS.json` using `bitwuzla`, `z3`, or `cvc5`:

```bash
for f in proofs/smt2/*.smt2; do
  printf "%-58s " "$(basename "$f")"
  bitwuzla "$f"
done
```

## What is in this repo

- `proofs/smt2/` — 23 standalone SMT-LIB 2.6 (`QF_BV` / `QF_BVFP`) proofs and `EXPECTED_RESULTS.json`.
- `schemas/` — JSON Schema Draft 2020-12 definitions for claims, counterexamples, search campaigns, and proof entries.
- `data/` — Normalized JSON datasets (`target_rom.json`, `claims_ledger.json`, `counterexamples.json`, `search_campaigns.json`, `blj_runaway_thresholds.json`, `memory_and_binary_audit.json`, `geometry_and_objects.json`, `vod_constraints.json`).
- `docs/` — Format guide (`docs/data-format.md`), methodology (`docs/methodology.md`), and the two open problems (`docs/open-problems.md`).

## License

MIT (`LICENSE`). No copyrighted game code, ROM bytes, or Nintendo assets are included.
