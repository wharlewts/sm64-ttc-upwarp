; SM64 (JP) Tick Tock Clock — Stopped-clock full-level Heave-Ho gfx/pos bound (G2)
; Expected verdict: unsat
; Scope: ACT_GROUND_POUND / ACT_GRABBED (Heave-Ho at y=-19) / ACT_AIR_HIT_WALL (Stopped clock).
; Proves |header.gfx.pos[1] - m->pos[1]| < 211.0f. Excludes align_with_floor.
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
(declare-const hh_off_bv (_ BitVec 32))
(define-fun p0 () Float32 ((_ to_fp 8 24) p0_bv))
(define-fun hh_off () Float32 ((_ to_fp 8 24) hh_off_bv))
(assert (in_range p0 ((_ to_fp 8 24) #xC3FA0000) ((_ to_fp 8 24) #x43FA0000)))
(assert (in_range hh_off ((_ to_fp 8 24) #xC3520000) ((_ to_fp 8 24) #x43520000)))
(define-fun g1 () Float32 (fadd p0 hh_off))
(assert (fp.geq (fp.abs (fsub g1 p0)) ((_ to_fp 8 24) #x43530000)))
(check-sat)
