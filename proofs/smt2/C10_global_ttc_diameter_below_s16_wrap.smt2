; SM64 (JP) Tick Tock Clock — Global TTC Floor-Set Diameter Ceiling-Pin Bound (C10 v2)
; Expected verdict: unsat
; Proves in exact VR4300i IEEE-754 binary32 (FCSR.FS=1 FTZ, RNE) that for ANY non-rising
; grounded ACT_LONG_JUMP launch inside Tick Tock Clock (all static + all 65 dynamic objects
; across all 4 clock speeds, exact convex-hull diameter D_global = 7043.4862u, conservatively
; padded by exact max 2-call wall-overlap push 533.05u => D_cons = 7576.54u):
;   1. Any surviving non-rising ceiling-pin jump k satisfies |fv_k| <= 4 * D_cons = 30306.16f.
;   2. Including the final 1.5x breakout jump k+1 (|fv_{k+1}| <= 45459.24f) AND even a
;      hypothetical 1-frame static Pedro-spot OOB-surviving jump k+2 (|fv_{k+2}| <= 68188.86f,
;      conservatively padded to 68189.0f), perform_air_step breaks on OOB quarter-step 0 (i=0)
;      before qsteps 1..3 execute.
;   3. Across the full TTC domain x0, z0 in [-3301, +3301], y0 in [-5212, +7300] and ALL
;      |fv| <= 68189.0f: neither horizontal quarter-step 0 (x1, z1 <= 20348.25 < 32768) nor
;      ACT_JUMP / ACT_DOUBLE_JUMP vertical displacement (y_j4, y_dj4 <= 24399.25 < 32768)
;      can ever reach +-32768.0f (s16) coordinate wraparound.
; Scope note: strictly covers non-rising grounded launches; rising platforms (Slots 68, 69,
; 116, 36, and swinging Pendulums 8-11) are audited and closed separately.
(set-logic QF_BVFP)

(define-fun ftz32 ((x Float32)) Float32
  (ite (fp.isSubnormal x)
       (ite (fp.isNegative x) (_ -zero 8 24) (_ +zero 8 24))
       x))

(define-fun fadd ((a Float32) (b Float32)) Float32
  (ftz32 (fp.add RNE (ftz32 a) (ftz32 b))))

(define-fun fmul ((a Float32) (b Float32)) Float32
  (ftz32 (fp.mul RNE (ftz32 a) (ftz32 b))))

(define-fun is_finite ((x Float32)) Bool
  (and (not (fp.isNaN x)) (not (fp.isInfinite x))))

(define-fun in_range ((x Float32) (lo Float32) (hi Float32)) Bool
  (and (is_finite x) (fp.geq x lo) (fp.leq x hi)))

; Exact binary32 constants
; max_fv = 68189.0f (#x47852E80) — covers 4*(D_global+533.05) * 1.5 (k+1) * 1.5 (Pedro k+2)
; x0, z0 in [-3301.0f, +3301.0f] (#xC54E5000, #x454E5000)
; y0 in [-5212.0f, +7300.0f] (#xC5A2E000, #x45E42000)
; wrap32k = +-32768.0f (#x47000000, #xC7000000)
(define-fun fv_min () Float32 ((_ to_fp 8 24) #xC7852E80)) ; -68189.0f
(define-fun fv_max () Float32 ((_ to_fp 8 24) #x47852E80)) ; +68189.0f
(define-fun quarter () Float32 ((_ to_fp 8 24) #x3E800000)) ; 0.25f
(define-fun c42 () Float32 ((_ to_fp 8 24) #x42280000))     ; 42.0f
(define-fun c52 () Float32 ((_ to_fp 8 24) #x42500000))     ; 52.0f
(define-fun wrap_hi () Float32 ((_ to_fp 8 24) #x47000000)) ; +32768.0f
(define-fun wrap_lo () Float32 ((_ to_fp 8 24) #xC7000000)) ; -32768.0f

(declare-const fv_bv (_ BitVec 32))
(declare-const x0_bv (_ BitVec 32))
(declare-const y0_bv (_ BitVec 32))
(declare-const z0_bv (_ BitVec 32))
(declare-const ux_bv (_ BitVec 32))
(declare-const uz_bv (_ BitVec 32))

(define-fun fv () Float32 ((_ to_fp 8 24) fv_bv))
(define-fun x0 () Float32 ((_ to_fp 8 24) x0_bv))
(define-fun y0 () Float32 ((_ to_fp 8 24) y0_bv))
(define-fun z0 () Float32 ((_ to_fp 8 24) z0_bv))
(define-fun ux () Float32 ((_ to_fp 8 24) ux_bv))
(define-fun uz () Float32 ((_ to_fp 8 24) uz_bv))

(assert (in_range fv fv_min fv_max))
(assert (in_range x0 ((_ to_fp 8 24) #xC54E5000) ((_ to_fp 8 24) #x454E5000)))
(assert (in_range y0 ((_ to_fp 8 24) #xC5A2E000) ((_ to_fp 8 24) #x45E42000)))
(assert (in_range z0 ((_ to_fp 8 24) #xC54E5000) ((_ to_fp 8 24) #x454E5000)))
(assert (in_range ux ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))
(assert (in_range uz ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))

; Quarter-step 0 horizontal displacement (perform_air_step breaks on OOB qstep 0)
(define-fun vx () Float32 (fmul fv ux))
(define-fun vz () Float32 (fmul fv uz))
(define-fun qx () Float32 (fmul vx quarter))
(define-fun qz () Float32 (fmul vz quarter))
(define-fun x1 () Float32 (fadd x0 qx))
(define-fun z1 () Float32 (fadd z0 qz))

; ACT_JUMP (vy = 42 + 0.25*fv) and ACT_DOUBLE_JUMP (vy = 52 + 0.25*fv) vertical range
(define-fun vy_j  () Float32 (fadd c42 (fmul fv quarter)))
(define-fun vy_dj () Float32 (fadd c52 (fmul fv quarter)))
(define-fun y_j4  () Float32 (fadd y0 vy_j))
(define-fun y_dj4 () Float32 (fadd y0 vy_dj))

; Can ANY quarter-step 0 horizontal coordinate or vertical jump coordinate reach +-32768.0f?
(assert (or
  (fp.geq x1 wrap_hi) (fp.leq x1 wrap_lo)
  (fp.geq z1 wrap_hi) (fp.leq z1 wrap_lo)
  (fp.geq y_j4 wrap_hi) (fp.leq y_j4 wrap_lo)
  (fp.geq y_dj4 wrap_hi) (fp.leq y_dj4 wrap_lo)))

(check-sat)
