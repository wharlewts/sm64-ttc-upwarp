# Data Format & Independent Verification

This repository stores only machine-readable data, JSON Schemas, standalone SMT-LIB 2.6 proofs, and plain Markdown documentation. There is no emulator code, search harness, ROM data, or game source code here.

## Why SMT-LIB 2.6 and JSON Schema

- **Solver-agnostic formal proofs:** Every formal bound and counterexample model in `proofs/smt2/` is written in standard SMT-LIB 2.6 (`QF_BV` and `QF_BVFP`) rather than tied to a single proof assistant or custom tool. Any compliant solver (`bitwuzla`, `z3`, `cvc5`) can check every file independently.
- **Tool-agnostic empirical records:** Every campaign, witness, threshold sweep, and audit summary in `data/` uses plain JSON validated against JSON Schema Draft 2020-12 files in `schemas/`. Any emulator, recompiler, TAS tool, or formal verifier can read, check, or extend the dataset without adopting a specific codebase.

## Repository Layout

| Path | Contents |
| --- | --- |
| `proofs/smt2/*.smt2` | 23 standalone SMT-LIB 2.6 proof and witness files (`QF_BV` / `QF_BVFP`). |
| `proofs/smt2/EXPECTED_RESULTS.json` | Expected solver verdict (`sat` or `unsat`), logic, scope notes, and reference solve time for each `.smt2` file. |
| `schemas/*.schema.json` | JSON Schema Draft 2020-12 contracts for claims, counterexamples, search campaigns, and SMT proof index entries. |
| `data/target_rom.json` | Target SM64 (JP) ROM identity hashes and virtual/physical RAM addresses (no copyrighted bytes). |
| `data/claims_ledger.json` | Master table of proved, refuted, searched, and open claims, plus explicit retractions (`R1`–`R6`). |
| `data/counterexamples.json` | Exact coordinates, yaws, IEEE-754 hex floats, actions, and explanations for every witness. |
| `data/search_campaigns.json` | Completed and in-progress bit-exact ROM search campaigns, frame counts, and peak metrics. |
| `data/blj_runaway_thresholds.json` | Exact placed-speed vs. normal-landing BLJ runaway threshold cliffs across TTC dynamic objects. |
| `data/memory_and_binary_audit.json` | Whole-ROM store audit (`37,419` stores), OOB buffer blast-radius audit, threads/FPU/race matrix, and carryover census. |
| `data/geometry_and_objects.json` | TTC static surface breakdown, death-plane coverage, wall raycast, and OOB-penetrating push-block coordinates. |
| `data/vod_constraints.json` | Observable HUD, geometry, and timing constraints from the 2013 recording. |

## Re-Verifying the 23 SMT-LIB 2.6 Proofs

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

Compare each line against `expected_verdict` in `proofs/smt2/EXPECTED_RESULTS.json`. All 23 files should match 100%. Note that floating-point bit-blasting queries (`V7a`–`V8b`) and bit-vector cross-product checks (`P1`, `P3`) solve fastest in `bitwuzla` (under ~40 seconds each); `z3` and `cvc5` may take longer on `QF_BVFP`.

## Appending New Results

To contribute new empirical searches, counterexamples, or proofs:

1. Validate modified JSON files against the matching schema in `schemas/`.
2. For new empirical runs in `data/search_campaigns.json`, confirm bit-exact parity with unmodified SM64 (JP) (`MD5 85d61f5525af708c9f1e84dce6dc10e9`), include exact clock settings, start constraints, run/frame counts, and update `totals`.
3. For new formal proofs, add standalone SMT-LIB 2.6 files under `proofs/smt2/` ending in `(check-sat)` and register them in `proofs/smt2/EXPECTED_RESULTS.json`.
4. Never commit ROM files, decompiled C code, or copyrighted game assets.
