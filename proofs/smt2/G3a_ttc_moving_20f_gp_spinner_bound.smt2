; SM64 (JP) Tick Tock Clock — Moving-clock 20-frame ground-pound spinner bound (G3a)
; Expected verdict: unsat
; Scope: 20-frame ACT_GROUND_POUND on Fast bhvTTCSpinner (r_yz=308.10, dtheta<=12000).
; Proves |header.gfx.pos[1] - m->pos[1]| < 336.0f. Excludes align_with_floor.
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

(declare-const plat_y_bv (_ BitVec 32))
(declare-const r_bv (_ BitVec 32))
(declare-const cos_mid_bv (_ BitVec 32))
(declare-const sin_half_bv (_ BitVec 32))
(define-fun plat_y () Float32 ((_ to_fp 8 24) plat_y_bv))
(define-fun r () Float32 ((_ to_fp 8 24) r_bv))
(define-fun cm () Float32 ((_ to_fp 8 24) cos_mid_bv))
(define-fun sh () Float32 ((_ to_fp 8 24) sin_half_bv))
(assert (in_range plat_y ((_ to_fp 8 24) #xC59C4000) ((_ to_fp 8 24) #x45DAC000)))
(assert (in_range r ((_ to_fp 8 24) #x00000000) ((_ to_fp 8 24) #x439A0CCD)))
(assert (in_range cm ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))
(assert (in_range sh ((_ to_fp 8 24) #xBF0B461C) ((_ to_fp 8 24) #x3F0B461C)))
(define-fun dy_total () Float32 (fmul ((_ to_fp 8 24) #x40000000) (fmul r (fmul cm sh))))
(define-fun p_end () Float32 (fadd plat_y dy_total))
(assert (fp.geq (fp.abs (fsub p_end plat_y)) ((_ to_fp 8 24) #x43A80000)))
(check-sat)
