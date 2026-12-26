; SM64 (JP) Tick Tock Clock — Adversarial 2-platform 21-frame ground-pound bound (G3c)
; Expected verdict: unsat
; Scope: 20-frame ACT_GROUND_POUND across two rotating solids plus 1 unsynced frame.
; Proves |header.gfx.pos[1] - m->pos[1]| < 1000.0f. Excludes align_with_floor.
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
(declare-const d1_bv (_ BitVec 32))
(declare-const d2_bv (_ BitVec 32))
(declare-const d3_bv (_ BitVec 32))
(define-fun p0 () Float32 ((_ to_fp 8 24) p0_bv))
(define-fun d1 () Float32 ((_ to_fp 8 24) d1_bv))
(define-fun d2 () Float32 ((_ to_fp 8 24) d2_bv))
(define-fun d3 () Float32 ((_ to_fp 8 24) d3_bv))
(assert (in_range p0 ((_ to_fp 8 24) #xC59C4000) ((_ to_fp 8 24) #x45DAC000)))
(assert (in_range d1 ((_ to_fp 8 24) #xC3C88000) ((_ to_fp 8 24) #x43C88000)))
(assert (in_range d2 ((_ to_fp 8 24) #xC3480000) ((_ to_fp 8 24) #x43480000)))
(assert (in_range d3 ((_ to_fp 8 24) #xC2BE0000) ((_ to_fp 8 24) #x42BE0000)))
(define-fun p_end () Float32 (fadd (fadd (fadd p0 d1) d2) d3))
(assert (fp.geq (fp.abs (fsub p_end p0)) ((_ to_fp 8 24) #x447A0000)))
(check-sat)
