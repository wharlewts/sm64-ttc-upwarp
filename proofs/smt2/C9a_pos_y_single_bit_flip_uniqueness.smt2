; SM64 (JP) Tick Tock Clock — Exact IEEE-754 Binary32 Single-Bit-Flip Uniqueness on pos[1] (C9a)
; Expected verdict: unsat
; Proves in exact QF_BVFP for gMarioStates[0].pos[1] (0x80339E40 in SM64 JP; data/target_rom.json)
; across EVERY IEEE-754 binary32 value y in the TTC lower shaft [-4300.0f, -2900.0f]
; (covering both Slot 46 bottom spinner [-4300, -4096] and lower shaft [-3300, -2900])
; and EVERY single-bit flip mask = (1 << b) for b in {0..31}:
;   Clause 1 (Exact Upper-Shaft Bit Partition):
;     If flipping bit b maps y to a finite upper-shaft coordinate y' in [-2200.0f, +1500.0f]
;     with upward jump dy = y' - y in [+1000.0f, +4500.0f], then b MUST lie in:
;       - {23, 24, 26, 30} when y in [-4300.0f, -4096.0f] (28/32 bits strictly excluded),
;       - {22, 24, 26, 30} when y in [-3300.0f, -2900.0f] (28/32 bits strictly excluded),
;       - {22, 23, 24, 26, 30} across the full [-4300.0f, -2900.0f] shaft (27/32 bits excluded).
;   Clause 2 (Exact Bit-24 Uniqueness for the 2013-Clip 2-Wedge Middle-Hand Landing Band):
;     On the 2013 clip column above bottom spinner Slot 46, landing alive on the middle clock
;     hand (y = -2487.0f) with 2 wedges of fall damage (check_fall_damage, mario_actions_airborne.c:78:
;     fallHeight = peakHeight - (-2487.0f) > 1150.0f => y' > -1337.0f) while remaining strictly
;     below the upper-deck ceiling (y = -173.0f, separating y = -2487 from y = -19) forces
;     y' in (-1337.0f, -173.0f). Out of all 32 single-bit flips on ANY y in [-4300.0f, -2900.0f],
;     bit 24 (mask = #x01000000, dividing magnitude by 4) is the UNIQUE bit that can enter this band.
(set-logic QF_BVFP)

(define-fun ftz32 ((x Float32)) Float32
  (ite (fp.isSubnormal x)
       (ite (fp.isNegative x) (_ -zero 8 24) (_ +zero 8 24))
       x))

(define-fun fsub ((a Float32) (b Float32)) Float32
  (ftz32 (fp.sub RNE (ftz32 a) (ftz32 b))))

(define-fun is_finite ((x Float32)) Bool
  (and (not (fp.isNaN x)) (not (fp.isInfinite x))))

(define-fun in_range ((x Float32) (lo Float32) (hi Float32)) Bool
  (and (is_finite x) (fp.geq x lo) (fp.leq x hi)))

; Exact 1-hot bitmask predicate: mask == (1 << b) for some b in 0..31
(define-fun is_single_bit ((m (_ BitVec 32))) Bool
  (and (not (= m #x00000000))
       (= (bvand m (bvsub m #x00000001)) #x00000000)))

(declare-const y_bv (_ BitVec 32))
(declare-const mask (_ BitVec 32))

(define-fun y  () Float32 ((_ to_fp 8 24) y_bv))
(define-fun y2 () Float32 ((_ to_fp 8 24) (bvxor y_bv mask)))
(define-fun dy () Float32 (fsub y2 y))

; Premise: y in TTC lower shaft [-4300.0f, -2900.0f], mask is a single-bit flip
(assert (in_range y ((_ to_fp 8 24) #xC5866000) ((_ to_fp 8 24) #xC5354000)))
(assert (is_single_bit mask))

; Named single-bit masks
(define-fun m22 () (_ BitVec 32) #x00400000) ; bit 22
(define-fun m23 () (_ BitVec 32) #x00800000) ; bit 23
(define-fun m24 () (_ BitVec 32) #x01000000) ; bit 24
(define-fun m26 () (_ BitVec 32) #x04000000) ; bit 26
(define-fun m30 () (_ BitVec 32) #x40000000) ; bit 30

(define-fun hits_upper_shaft () Bool
  (and (in_range y2 ((_ to_fp 8 24) #xC5098000) ((_ to_fp 8 24) #x44BB8000)) ; [-2200, +1500]
       (in_range dy ((_ to_fp 8 24) #x447A0000) ((_ to_fp 8 24) #x458CA000)))) ; [+1000, +4500]

; Violation of Clause 1a: hits upper shaft with bit outside {22,23,24,26,30}
(define-fun viol_1a () Bool
  (and hits_upper_shaft
       (not (or (= mask m22) (= mask m23) (= mask m24) (= mask m26) (= mask m30)))))

; Violation of Clause 1b: in Slot 46 band [-4300, -4096], bit 22 hits upper shaft
(define-fun viol_1b () Bool
  (and (fp.leq y ((_ to_fp 8 24) #xC5800000)) hits_upper_shaft (= mask m22)))

; Violation of Clause 1c: in lower shaft band [-3300, -2900], bit 23 hits upper shaft
(define-fun viol_1c () Bool
  (and (fp.geq y ((_ to_fp 8 24) #xC54E4000)) hits_upper_shaft (= mask m23)))

; Violation of Clause 2: ANY bit other than bit 24 enters the 2013-clip 2-wedge landing band
; (y2 < -173.0f upper ceiling AND fsub(y2, -2487.0f) > 1150.0f fall-damage threshold)
(define-fun hits_2013_band () Bool
  (and (is_finite y2)
       (fp.lt y2 ((_ to_fp 8 24) #xC32D0000)) ; y2 < -173.0f
       (fp.gt (fsub y2 ((_ to_fp 8 24) #xC51B7000)) ((_ to_fp 8 24) #x448FC000)))) ; y2 - (-2487) > 1150

(define-fun viol_2 () Bool
  (and hits_2013_band (not (= mask m24))))

(assert (or viol_1a viol_1b viol_1c viol_2))

(check-sat)
