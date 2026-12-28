# Data Format & Independent Verification

This repository stores only machine-readable data, JSON Schemas, standalone SMT-LIB 2.6 proofs, and plain Markdown documentation. There is no emulator code, search harness, ROM data, or game source code here.

## Why SMT-LIB 2.6 and JSON Schema

- **Solver-agnostic formal proofs:** Every formal bound and counterexample model in `proofs/smt2/` is written in standard SMT-LIB 2.6 (`QF_BV` and `QF_BVFP`) rather than tied to a single proof assistant or custom tool. Any compliant solver (`bitwuzla`, `z3`, `cvc5`) can check every file independently.
- **Tool-agnostic empirical records:** Every campaign, witness, threshold sweep, and audit summary in `data/` uses plain JSON validated against JSON Schema Draft 2020-12 files in `schemas/`. Any emulator, recompiler, TAS tool, or formal verifier can read, check, or extend the dataset without adopting a specific codebase.

## Repository Layout

| Path | Contents |
| --- | --- |
| `proofs/smt2/*.smt2` | 32 standalone SMT-LIB 2.6 proof and witness files (`QF_BV` / `QF_BVFP`). |
| `proofs/smt2/EXPECTED_RESULTS.json` | Expected solver verdict (`sat` or `unsat`), logic, scope notes, and reference solve time for each `.smt2` file. |
| `schemas/*.schema.json` | JSON Schema Draft 2020-12 contracts for claims, counterexamples, search campaigns, replay checkpoints, and SMT proof index entries. |
| `data/target_rom.json` | Target SM64 (JP) ROM identity hashes and virtual/physical RAM addresses (no copyrighted bytes). |
| `data/claims_ledger.json` | Master table of proved, refuted, searched, and open claims, plus explicit retractions (`R1`–`R8`). |
| `data/counterexamples.json` | Exact coordinates, yaws, IEEE-754 hex floats, actions, and explanations for every witness. |
| `data/search_campaigns.json` | Completed and in-progress bit-exact ROM search campaigns, frame counts, and peak metrics. |
| `data/blj_runaway_thresholds.json` | Exact placed-speed vs. normal-landing BLJ runaway threshold cliffs across TTC dynamic objects. |
| `data/memory_and_binary_audit.json` | Whole-ROM store audit (`37,419` stores), OOB buffer blast-radius audit, threads/FPU/race matrix, and carryover census. |
| `data/geometry_and_objects.json` | TTC static surface breakdown, death-plane coverage, wall raycast, and OOB-penetrating push-block coordinates. |
| `data/vod_constraints.json` | Observable HUD, geometry, and timing constraints from the 2013 recording. |
| [`data/replay_checkpoints.json`](../data/replay_checkpoints.json) | Fixed P1 power-on replay provenance, Slot 46 contact ranges and independent observations. |

## JP power-on replay checkpoints

[`replay_checkpoints.json`](../data/replay_checkpoints.json) describes two fixed signed-byte P1 TAS replays on the unmodified [JP ROM](../data/target_rom.json). Both reached the bottom spinner. **Neither reproduced the upwarp.** These observations do not change the search totals, proofs or cause assessment.

| Movie | Clock | First TTC poll | Slot 46 contact, inclusive | Y = −4207 | Idle at that Y |
| --- | --- | ---: | ---: | ---: | ---: |
| `stop-exact` | Stopped (3) | 5924 | 6088–6140 (53 polls) | 6091–6140 | 6121–6140 |
| `slow-contact` | Slow (0) | 5780 | 6019–6040 (22 polls) | None | None |

### Input and scope

The prefix uses the additional Mupen movie (file 12639) from [TASVideos 4490M, Super Mario 64 “1 Key”](https://tasvideos.org/4490M) by Tyler_Kehne, mkdasher, sonicpacker, snark, SilentSlayers, ToT, Plush, Dabs, Gaehne D, Eru, sm64expert, dar gos, Superdavo0001 and IsaacA. Poll 0 is an explicit neutral sample. Polls 1–5522 copy source samples 0–5521. The new tails begin at poll 5523. The first different sample relative to the aligned source is 5524.

Each movie has 1,919 polls with at least one raw axis outside ±80. The largest absolute axis value is 128. **Retail controller feasibility remains unverified.** At contact the sampled HUD fields recorded 4 lives, 0 coins, 0 stars and 8 health wedges. The [recording](../data/vod_constraints.json) shows 7 lives, 4 coins, 60 stars and a visible power meter. These movies test access to the spinner. They do not reconstruct the recorded route.

### Measurement

Each movie ran twice on the RattleN64 JP probe (IPL3, 8 MiB) and twice on the Mupen64Plus 2.6.0 pure interpreter with a read-only observer. The two cold boots in each backend produced identical P1 traces. The observer ignored the initial `osContInit` query, advanced on `osContStartReadData` and checked each previous response against the game's P1 buffer. Counting the query as a game read shifts the input stream by one sample.

All 12,182 corresponding polls agreed on input bytes, CPU-visible timer, level, clock setting, position bits, action, camera pointer and yaw, platform, floor owner and height, graphics Y, spinner identity and state, health, HUD words and area update count where available. The JP backing-memory timer lagged the CPU-visible value by one at delivery throughout. Keep both observations. This comparison leaves unobserved state, rendered images, write attribution and hardware timing open.

- Start from power-on with an erased save and one P1 controller. Use the unchanged movie for each boot. No savestate, placed spawn, ROM patch or game-memory edit enters these records.
- Index by actual P1 pad read from zero. Sample the state at delivery before the game processes that input. Exclude controller initialization queries from the count. The final row precedes the effect of the last input.
- Require level 14, clock 0 or 3 and active Slot 46 at `0x80342e58` with center `(1102, -4233, 1682)` and behavior matching the relocated `bhvTTCSpinner`. Both Mario's current platform and floor owner must point to that slot. Airborne approaches fall outside this test.
- Ranges include both endpoints. A null range means no matching contact sample. Exact Y requires Mario's physics, graphics and floor heights to equal binary32 `0xc5837800` (−4207). Exact idle additionally requires action `0x0c400201`. Pitch uses unsigned 16-bit angle units per poll. Final position words are binary32 X, Y and Z. Camera yaw is signed 16-bit.
- `max_ttc_rise_per_poll` is the maximum change in physics Y between adjacent level-14 samples. Both movies reached +69 units. Samples cannot rule out changes between polls.
- `jp_steps` and `jp_contact_vi` refer to RattleN64 model steps through the final delivery and the VI counters at first and last contact. Neither quantity measures elapsed time on the original console.

### Checking the records

Validate the data with [the Draft 2020-12 schema](../schemas/replay_checkpoints.schema.json). The following command checks the inclusive ranges, contact counts and pitch arithmetic using `jq`.

```sh
jq -e 'all(.replays[];
  .ttc_first_poll <= .contact_polls[0] and
  .contact_polls[1] < .polls and
  .contact_count == .contact_polls[1] - .contact_polls[0] + 1 and
  .pitch_last == ((.pitch_first + (.contact_count - 1) * .pitch_step) % 65536)
)' data/replay_checkpoints.json
```

The source and movie digests cover entire M64 files. `p1_sha256` covers the four-byte records after the 1024-byte header. The probe digest covers the executable, the observer digest covers its C source, and trace and event digests cover the complete files. These hashes allow comparison with separately held artifacts. The archive omits the movies, logs and executables, so the metadata alone cannot reproduce the runs.

## Re-Verifying the 32 SMT-LIB 2.6 Proofs

Every `.smt2` file ends cleanly with `(check-sat)` and outputs a single `sat` or `unsat` verdict with no solver-specific flags required.

Using `bitwuzla`:

```bash
for f in proofs/smt2/*.smt2; do
  printf "%-58s " "$(basename "$f")"
  bitwuzla "$f"
done
```

Using `z3` or `cvc5`:

```bash
for f in proofs/smt2/*.smt2; do
  printf "%-58s " "$(basename "$f")"
  z3 "$f"        # or: cvc5 "$f"
done
```

Compare each line against `expected_verdict` in `proofs/smt2/EXPECTED_RESULTS.json`. All 32 files should match 100%. Note that floating-point bit-blasting queries (`V7a`–`V8b`, `C8`) and bit-vector cross-product checks (`P1`, `P3`) solve cleanly in `z3` (4.13.3+) and `bitwuzla`.

## Appending New Results

To contribute new empirical searches, counterexamples, or proofs:

1. Validate modified JSON files against the matching schema in `schemas/`.
2. For new empirical runs in `data/search_campaigns.json`, confirm bit-exact parity with unmodified SM64 (JP) (`MD5 85d61f5525af708c9f1e84dce6dc10e9`), include exact clock settings, start constraints, run/frame counts, and update `totals`.
3. For new formal proofs, add standalone SMT-LIB 2.6 files under `proofs/smt2/` ending in `(check-sat)` and register them in `proofs/smt2/EXPECTED_RESULTS.json`.
4. Never commit ROM files, decompiled C code, or copyrighted game assets.
