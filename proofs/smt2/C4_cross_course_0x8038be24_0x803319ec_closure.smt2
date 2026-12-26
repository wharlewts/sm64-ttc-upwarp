; SM64 (JP) Tick Tock Clock — Cross-Course RAM Addresses 0x8038BE24 & 0x803319EC Closure (C4)
; Expected verdict: unsat
; Proves in QF_BV that the two cross-course memory addresses previously audited:
;   (1) 0x8038BE24 = static s32 sRegister (src/engine/level_script.c:55, level_script.o .bss+0x84, 4 bytes)
;   (2) 0x803319EC = static s16 sTTCSpinnerSpeeds[2..3] = {200, 0} (full table {200, 600, 200, 0},
;                    src/game/behaviors/ttc_spinner.inc.c:9-14, obj_behaviors_2.o .data+0x2bc,
;                    8 bytes at [0x803319E8..0x803319EF], 0 ROM stores in SM64 JP)
; are strictly disjoint from every protected region in P_FULL:
;   - gMarioStates[0]   [0x80339E00, 0x80339EC7]
;   - gMarioObject ptr  [0x8035FDE8, 0x8035FDEB]
;   - gMarioPlatform    [0x8032FED4, 0x8032FED7]
;   - .main .text       [0x80246000, 0x8032C61F]
;   - .engine .text     [0x80378800, 0x80385F8F]
;   - 5 thread stacks   [0x80200A00..0x802071FF] U [0x80364CB0..0x80365CAF]
;   - gObjectPool (JP)  [0x8033C118, 0x8035FB17] (240 x 0x260)
(set-logic QF_BV)

(declare-const ea (_ BitVec 32))

; ea lies in either sRegister [0x8038BE24..0x8038BE27] or sTTCSpinnerSpeeds [0x803319E8..0x803319EF]
(define-fun in_range_bv ((x (_ BitVec 32)) (lo (_ BitVec 32)) (hi (_ BitVec 32))) Bool
  (and (bvuge x lo) (bvule x hi)))

(assert (or
  (in_range_bv ea #x8038BE24 #x8038BE27)
  (in_range_bv ea #x803319E8 #x803319EF)))

; Can ea overlap ANY byte of P_FULL or gObjectPool?
(assert (or
  (in_range_bv ea #x80339E00 #x80339EC7) ; T_MARIO_STATE_FULL
  (in_range_bv ea #x8035FDE8 #x8035FDEB) ; T_MARIO_OBJECT_PTR
  (in_range_bv ea #x8032FED4 #x8032FED7) ; T_MARIO_PLATFORM_PTR
  (in_range_bv ea #x80246000 #x8032C61F) ; T_CODE_MAIN_TEXT
  (in_range_bv ea #x80378800 #x80385F8F) ; T_CODE_ENGINE_TEXT
  (in_range_bv ea #x80200A00 #x802071FF) ; T_THREAD_STACKS (threads 1-4)
  (in_range_bv ea #x80364CB0 #x80365CAF) ; T_THREAD_STACKS (thread 5)
  (in_range_bv ea #x8033C118 #x8035FB17) ; gObjectPool (JP: 240 x 0x260)
))

(check-sat)
