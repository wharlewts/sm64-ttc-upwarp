; SM64 (JP) Tick Tock Clock — Clock 3 (Stopped) Slot 30 Ceiling-Pin (s16) Wraparound Closure (C7)
; Expected verdict: unsat
; Proves in exact VR4300i IEEE-754 binary32 (FCSR.FS=1 FTZ, RNE) that for any TTC horizontal
; coordinate in [-2490.0f, +2490.0f] (interior shaft [-2254, +2254] plus all 9 OOB push-block
; extensions up to +/-2490) and any TTC vertical coordinate y0 in [-5212.0f, +7300.0f]
; (including Slot 30 bhvTTCCog at (-708, -1606, -1589) on TTC_SPEED_STOPPED = Clock 3),
; and any BLJ forwardVel up to |forwardVel| <= 12100.0f (> 2.08x the observed Clock 3 Slot 30
; normal-landing full-ROM record of 5,813.9 / zero-copy 5,816.0):
;   (1) Across ALL 4 horizontal quarter-steps (c1..c4) in X or Z, no coordinate reaches the
;       (s16) wraparound / PU boundary +/-32768.0f;
;   (2) Across ALL forwardVel-coupled vertical jump actions (ACT_JUMP / ACT_STEEP_JUMP:
;       42 + 0.25*fv, ACT_DOUBLE_JUMP: 52 + 0.25*fv, ACT_LONG_JUMP: 30, and bounce negation
;       -vy/2) over ALL 4 vertical quarter-steps (y1..y4), no y_k reaches +/-32768.0f.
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

(declare-const c0_bv (_ BitVec 32))
(declare-const y0_bv (_ BitVec 32))
(declare-const fv_bv (_ BitVec 32))
(declare-const sv_bv (_ BitVec 32))
(declare-const act_sel (_ BitVec 2))

(define-fun c0 () Float32 ((_ to_fp 8 24) c0_bv))
(define-fun y0 () Float32 ((_ to_fp 8 24) y0_bv))
(define-fun fv () Float32 ((_ to_fp 8 24) fv_bv))
(define-fun sv () Float32 ((_ to_fp 8 24) sv_bv))

; Full TTC horizontal span including OOB push blocks: [-2490.0f, +2490.0f]
(assert (in_range c0 ((_ to_fp 8 24) #xC51BA000) ((_ to_fp 8 24) #x451BA000)))
; Full TTC playable vertical span (contains Slot 30 y = -1606.0f): [-5212.0f, +7300.0f]
(assert (in_range y0 ((_ to_fp 8 24) #xC5A2E000) ((_ to_fp 8 24) #x45E42000)))
; BLJ speed up to |fv| <= 12100.0f (>2.08x Slot 30 Clock 3 record of 5813.9)
(assert (in_range fv ((_ to_fp 8 24) #xC63D1000) ((_ to_fp 8 24) #x463D1000)))
; Exact trig range sins/coss in [-1.0f, +1.0f]
(assert (in_range sv ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))

; 4 horizontal quarter-steps
(define-fun four () Float32 ((_ to_fp 8 24) #x40800000))
(define-fun qvc () Float32 (fdiv (fmul fv sv) four))
(define-fun c1 () Float32 (fadd c0 qvc))
(define-fun c2 () Float32 (fadd c1 qvc))
(define-fun c3 () Float32 (fadd c2 qvc))
(define-fun c4 () Float32 (fadd c3 qvc))

; All forwardVel-coupled jump / bounce vy formulas:
;   0: ACT_JUMP / ACT_STEEP_JUMP -> 42.0f + 0.25f * fv
;   1: ACT_DOUBLE_JUMP           -> 52.0f + 0.25f * fv
;   2: ACT_LONG_JUMP             -> 30.0f
;   3: Bounce negation of ACT_JUMP -> -0.5f * (42.0f + 0.25f * fv)
(define-fun vy_jump () Float32 (fadd ((_ to_fp 8 24) #x42280000) (fmul ((_ to_fp 8 24) #x3E800000) fv)))
(define-fun vy_dbl  () Float32 (fadd ((_ to_fp 8 24) #x42500000) (fmul ((_ to_fp 8 24) #x3E800000) fv)))
(define-fun vy_lj   () Float32 ((_ to_fp 8 24) #x41F00000))
(define-fun vy_bnc  () Float32 (fmul ((_ to_fp 8 24) #xBF000000) vy_jump))

(define-fun vy () Float32
  (ite (= act_sel #b00) vy_jump
    (ite (= act_sel #b01) vy_dbl
      (ite (= act_sel #b10) vy_lj vy_bnc))))

(define-fun qvy () Float32 (fdiv vy four))
(define-fun y1 () Float32 (fadd y0 qvy))
(define-fun y2 () Float32 (fadd y1 qvy))
(define-fun y3 () Float32 (fadd y2 qvy))
(define-fun y4 () Float32 (fadd y3 qvy))

(define-fun wrap_hi () Float32 ((_ to_fp 8 24) #x47000000)) ; +32768.0f
(define-fun wrap_lo () Float32 ((_ to_fp 8 24) #xC7000000)) ; -32768.0f

(define-fun wraps ((v Float32)) Bool
  (or (fp.geq v wrap_hi) (fp.leq v wrap_lo)))

; Can ANY intermediate or final quarter-step (1..4) horizontally or vertically wrap (s16)?
(assert (or
  (wraps c1) (wraps c2) (wraps c3) (wraps c4)
  (wraps y1) (wraps y2) (wraps y3) (wraps y4)))

(check-sat)
