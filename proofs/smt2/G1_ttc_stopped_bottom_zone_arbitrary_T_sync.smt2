; SM64 (JP) Tick Tock Clock — Stopped-clock bottom-zone gfx/pos sync (G1)
; Expected verdict: unsat
; Scope: ACT_GROUND_POUND / ACT_GRABBED / ACT_AIR_HIT_WALL in TTC bottom zone (Stopped clock).
; Explicitly excludes align_with_floor (refuted separately in data/counterexamples.json).
(set-logic QF_BVFP)
; VR4300i COP1 FPU (FCSR.FS = 1, RM = RNE):
; Flush-to-Zero on subnormal inputs & outputs, IEEE-754 RNE rounding.
(define-fun ftz32 ((x Float32)) Float32
  (ite (fp.isSubnormal x)
       (ite (fp.isNegative x) (_ -zero 8 24) (_ +zero 8 24))
       x))

(define-fun fadd ((a Float32) (b Float32)) Float32
  (ftz32 (fp.add RNE (ftz32 a) (ftz32 b))))

(define-fun fsub ((a Float32) (b Float32)) Float32
  (ftz32 (fp.sub RNE (ftz32 a) (ftz32 b))))

(define-fun fmul ((a Float32) (b Float32)) Float32
  (ftz32 (fp.mul RNE (ftz32 a) (ftz32 b))))

(define-fun fdiv ((a Float32) (b Float32)) Float32
  (ftz32 (fp.div RNE (ftz32 a) (ftz32 b))))

(define-fun cast_s16_f32 ((y Float32)) Float32
  ((_ to_fp 8 24) RNE ((_ extract 15 0) ((_ fp.to_sbv 32) RTZ (ftz32 y)))))

(define-fun is_finite ((x Float32)) Bool
  (and (not (fp.isNaN x)) (not (fp.isInfinite x))))

(define-fun in_range ((x Float32) (lo Float32) (hi Float32)) Bool
  (and (is_finite x) (fp.geq x lo) (fp.leq x hi)))

(declare-const p0_bv (_ BitVec 32))
(declare-const p_step_bv (_ BitVec 32))
(declare-const yoff_bv (_ BitVec 32))
(declare-const gp_sync Bool)
(declare-const act_kind (_ BitVec 2))
(define-fun p0 () Float32 ((_ to_fp 8 24) p0_bv))
(define-fun g0 () Float32 p0)
(define-fun p_step () Float32 ((_ to_fp 8 24) p_step_bv))
(define-fun yoff () Float32 ((_ to_fp 8 24) yoff_bv))
(assert (in_range p0 ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (in_range p_step ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (in_range yoff ((_ to_fp 8 24) #x40000000) ((_ to_fp 8 24) #x41A00000)))
(define-fun p1 () Float32 (ite (= act_kind (_ bv0 2)) p_step (ite (= act_kind (_ bv1 2)) (ite gp_sync (fadd p0 yoff) p0) p0)))
(define-fun g1 () Float32 (ite (= act_kind (_ bv0 2)) p_step (ite (= act_kind (_ bv1 2)) (ite gp_sync (fadd p0 yoff) g0) g0)))
(assert (fp.gt (fp.abs (fsub g1 p1)) ((_ to_fp 8 24) #x00000000)))
(check-sat)
