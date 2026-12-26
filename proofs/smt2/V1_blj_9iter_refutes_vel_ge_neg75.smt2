; SM64 (JP) Tick Tock Clock — 9-iteration BLJ refutation of unconditional vel[1] >= -75.0f (V1)
; Expected verdict: sat
; Uncapped negative forwardVel in SM64 (JP) after 9 BLJs feeds set_mario_y_vel_based_on_fspeed,
; producing vel[1] < -75.0f in exact VR4300i binary32 arithmetic.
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

(declare-const fvel0_bv (_ BitVec 32))
(define-fun fvel0 () Float32 ((_ to_fp 8 24) fvel0_bv))
(assert (= fvel0 ((_ to_fp 8 24) #xC1800000)))
(define-fun fvel1_raw () Float32 (fmul fvel0 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel1 () Float32 (ite (fp.gt fvel1_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel1_raw))
(define-fun fvel2_raw () Float32 (fmul fvel1 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel2 () Float32 (ite (fp.gt fvel2_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel2_raw))
(define-fun fvel3_raw () Float32 (fmul fvel2 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel3 () Float32 (ite (fp.gt fvel3_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel3_raw))
(define-fun fvel4_raw () Float32 (fmul fvel3 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel4 () Float32 (ite (fp.gt fvel4_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel4_raw))
(define-fun fvel5_raw () Float32 (fmul fvel4 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel5 () Float32 (ite (fp.gt fvel5_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel5_raw))
(define-fun fvel6_raw () Float32 (fmul fvel5 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel6 () Float32 (ite (fp.gt fvel6_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel6_raw))
(define-fun fvel7_raw () Float32 (fmul fvel6 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel7 () Float32 (ite (fp.gt fvel7_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel7_raw))
(define-fun fvel8_raw () Float32 (fmul fvel7 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel8 () Float32 (ite (fp.gt fvel8_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel8_raw))
(define-fun fvel9_raw () Float32 (fmul fvel8 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel9 () Float32 (ite (fp.gt fvel9_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel9_raw))
(define-fun vel_y_jump () Float32 (fadd ((_ to_fp 8 24) #x42280000) (fmul fvel9 ((_ to_fp 8 24) #x3E800000))))
(assert (fp.lt vel_y_jump ((_ to_fp 8 24) #xC2960000)))
(check-sat)
