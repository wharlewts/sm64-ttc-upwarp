; SM64 (JP) Tick Tock Clock — Bit-24 Flip Sufficiency Positive Control on pos[1] (C9b)
; Expected verdict: sat
; Positive control paired with C9a: confirms in exact QF_BVFP that flipping bit 24 (#x01000000)
; of gMarioStates[0].pos[1] (0x80339E40) at the documented Slot 46 bottom-spinner coordinate
; y = -4207.0f (#xC5837800, data/target_rom.json) yields exact y' = -1051.75f (#xC4837800),
; upward jump dy = +3155.25f, strictly below the -173.0f upper-deck ceiling, and exact fall
; height onto the -2487.0f middle clock hand of 1435.25f in (1150.0f, 3000.0f] (2 wedges of
; fall damage per check_fall_damage, mario_actions_airborne.c:78-85).
(set-logic QF_BVFP)

(define-fun ftz32 ((x Float32)) Float32
  (ite (fp.isSubnormal x)
       (ite (fp.isNegative x) (_ -zero 8 24) (_ +zero 8 24))
       x))

(define-fun fsub ((a Float32) (b Float32)) Float32
  (ftz32 (fp.sub RNE (ftz32 a) (ftz32 b))))

(define-fun is_finite ((x Float32)) Bool
  (and (not (fp.isNaN x)) (not (fp.isInfinite x))))

(declare-const y_bv (_ BitVec 32))
(declare-const mask (_ BitVec 32))

(assert (= y_bv #xC5837800)) ; -4207.0f
(assert (= mask #x01000000)) ; bit 24

(define-fun y  () Float32 ((_ to_fp 8 24) y_bv))
(define-fun y2 () Float32 ((_ to_fp 8 24) (bvxor y_bv mask)))
(define-fun dy () Float32 (fsub y2 y))
(define-fun fh () Float32 (fsub y2 ((_ to_fp 8 24) #xC51B7000))) ; y2 - (-2487.0f)

(assert (is_finite y2))
(assert (= (bvxor y_bv mask) #xC4837800)) ; -1051.75f
(assert (= dy ((_ to_fp 8 24) #x45453400))) ; +3155.25f
(assert (fp.lt y2 ((_ to_fp 8 24) #xC32D0000))) ; < -173.0f upper ceiling
(assert (fp.gt fh ((_ to_fp 8 24) #x448FC000))) ; > 1150.0f (2-wedge threshold)
(assert (fp.leq fh ((_ to_fp 8 24) #x453B8000))) ; <= 3000.0f (below 4-wedge threshold)

(check-sat)
