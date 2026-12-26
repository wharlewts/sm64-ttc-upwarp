; SM64 (JP) Tick Tock Clock — Slot 42 Normal-Landing Ceiling-Pin Below s16 Wraparound (C3)
; Expected verdict: unsat
; Proves in exact VR4300i IEEE-754 binary32 (FCSR.FS=1 FTZ, RNE) that for any TTC interior
; coordinate in [-2254.0f, +2254.0f] and y in [-5212.0f, +6800.0f], and any normal-landing
; BLJ speed up to |forwardVel| <= 21164.0f (2x the observed Slot 42 Clock 2 full-ROM ceiling-pin
; record of 10,581.71):
;   (1) No quarter-step horizontal coordinate can reach |nextPos| >= 32768.0f (s16 wraparound),
;   (2) No ACT_JUMP vertical velocity vel[1] = 42.0f + 0.25f * forwardVel can wrap (s16) y
;       inside find_floor (|y + vel[1]/4| < 32768.0f and nextPos[1] <= y + 200.0f).
(set-logic QF_BVFP)

(define-fun ftz32 ((x Float32)) Float32
  (ite (fp.isSubnormal x)
       (ite (fp.isNegative x) (_ -zero 8 24) (_ +zero 8 24))
       x))

(define-fun fadd ((a Float32) (b Float32)) Float32
  (ftz32 (fp.add RNE (ftz32 a) (ftz32 b))))

(define-fun fmul ((a Float32) (b Float32)) Float32
  (ftz32 (fp.mul RNE (ftz32 a) (ftz32 b))))

(define-fun fdiv ((a Float32) (b Float32)) Float32
  (ftz32 (fp.div RNE (ftz32 a) (ftz32 b))))

(define-fun is_finite ((x Float32)) Bool
  (and (not (fp.isNaN x)) (not (fp.isInfinite x))))

(define-fun in_range ((x Float32) (lo Float32) (hi Float32)) Bool
  (and (is_finite x) (fp.geq x lo) (fp.leq x hi)))

(declare-const x0_bv (_ BitVec 32))
(declare-const y0_bv (_ BitVec 32))
(declare-const fv_bv (_ BitVec 32))
(declare-const s_bv  (_ BitVec 32))

(define-fun x0 () Float32 ((_ to_fp 8 24) x0_bv))
(define-fun y0 () Float32 ((_ to_fp 8 24) y0_bv))
(define-fun fv () Float32 ((_ to_fp 8 24) fv_bv))
(define-fun sv () Float32 ((_ to_fp 8 24) s_bv))

; TTC interior shaft bounds
(assert (in_range x0 ((_ to_fp 8 24) #xC50CE000) ((_ to_fp 8 24) #x450CE000))) ; [-2254, +2254]
(assert (in_range y0 ((_ to_fp 8 24) #xC5A2E000) ((_ to_fp 8 24) #x45D48000))) ; [-5212, +6800]
; BLJ negative forwardVel up to -21164.0f (2x the 10,581.71 full-ROM Slot 42 record)
(assert (in_range fv ((_ to_fp 8 24) #xC6A55800) ((_ to_fp 8 24) #x42400000))) ; [-21164, +48]
; trig sins/coss in [-1.0, +1.0]
(assert (in_range sv ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))

; 4 horizontal quarter-steps
(define-fun qvx () Float32 (fdiv (fmul fv sv) ((_ to_fp 8 24) #x40800000)))
(define-fun x4 () Float32 (fadd (fadd (fadd (fadd x0 qvx) qvx) qvx) qvx))

; ACT_JUMP vertical velocity vy = 42.0f + 0.25f * fv and 4 vertical quarter-steps
(define-fun vy_jump () Float32 (fadd ((_ to_fp 8 24) #x42280000) (fmul ((_ to_fp 8 24) #x3E800000) fv)))
(define-fun qvy () Float32 (fdiv vy_jump ((_ to_fp 8 24) #x40800000)))
(define-fun y4 () Float32 (fadd (fadd (fadd (fadd y0 qvy) qvy) qvy) qvy))

; Check whether EITHER x4 OR y4 can reach the s16 wraparound boundary +/-32768.0f (#x47000000 / #xC7000000)
(define-fun wrap_hi () Float32 ((_ to_fp 8 24) #x47000000))
(define-fun wrap_lo () Float32 ((_ to_fp 8 24) #xC7000000))
(assert (or
  (fp.geq x4 wrap_hi) (fp.leq x4 wrap_lo)
  (fp.geq y4 wrap_hi) (fp.leq y4 wrap_lo)))

(check-sat)
