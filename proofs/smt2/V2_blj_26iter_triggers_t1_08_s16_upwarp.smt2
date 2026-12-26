; SM64 (JP) Tick Tock Clock — 26-iteration BLJ (s16) wraparound upwarp witness (V2)
; Expected verdict: sat
; Models 26 consecutive BLJ multiplications followed by ACT_JUMP and perform_air_step,
; showing same-frame (s16) coordinate wraparound rise >= +3000.0f.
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
(define-fun fvel10_raw () Float32 (fmul fvel9 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel10 () Float32 (ite (fp.gt fvel10_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel10_raw))
(define-fun fvel11_raw () Float32 (fmul fvel10 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel11 () Float32 (ite (fp.gt fvel11_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel11_raw))
(define-fun fvel12_raw () Float32 (fmul fvel11 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel12 () Float32 (ite (fp.gt fvel12_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel12_raw))
(define-fun fvel13_raw () Float32 (fmul fvel12 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel13 () Float32 (ite (fp.gt fvel13_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel13_raw))
(define-fun fvel14_raw () Float32 (fmul fvel13 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel14 () Float32 (ite (fp.gt fvel14_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel14_raw))
(define-fun fvel15_raw () Float32 (fmul fvel14 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel15 () Float32 (ite (fp.gt fvel15_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel15_raw))
(define-fun fvel16_raw () Float32 (fmul fvel15 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel16 () Float32 (ite (fp.gt fvel16_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel16_raw))
(define-fun fvel17_raw () Float32 (fmul fvel16 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel17 () Float32 (ite (fp.gt fvel17_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel17_raw))
(define-fun fvel18_raw () Float32 (fmul fvel17 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel18 () Float32 (ite (fp.gt fvel18_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel18_raw))
(define-fun fvel19_raw () Float32 (fmul fvel18 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel19 () Float32 (ite (fp.gt fvel19_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel19_raw))
(define-fun fvel20_raw () Float32 (fmul fvel19 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel20 () Float32 (ite (fp.gt fvel20_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel20_raw))
(define-fun fvel21_raw () Float32 (fmul fvel20 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel21 () Float32 (ite (fp.gt fvel21_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel21_raw))
(define-fun fvel22_raw () Float32 (fmul fvel21 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel22 () Float32 (ite (fp.gt fvel22_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel22_raw))
(define-fun fvel23_raw () Float32 (fmul fvel22 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel23 () Float32 (ite (fp.gt fvel23_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel23_raw))
(define-fun fvel24_raw () Float32 (fmul fvel23 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel24 () Float32 (ite (fp.gt fvel24_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel24_raw))
(define-fun fvel25_raw () Float32 (fmul fvel24 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel25 () Float32 (ite (fp.gt fvel25_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel25_raw))
(define-fun fvel26_raw () Float32 (fmul fvel25 ((_ to_fp 8 24) #x3FC00000)))
(define-fun fvel26 () Float32 (ite (fp.gt fvel26_raw ((_ to_fp 8 24) #x42400000)) ((_ to_fp 8 24) #x42400000) fvel26_raw))
(define-fun vel_y_jump () Float32 (fadd ((_ to_fp 8 24) #x42280000) (fmul fvel26 ((_ to_fp 8 24) #x3E800000))))
(declare-const pos_y0_bv (_ BitVec 32))
(define-fun pos_y0 () Float32 ((_ to_fp 8 24) pos_y0_bv))
(assert (in_range pos_y0 ((_ to_fp 8 24) #xC5838000) ((_ to_fp 8 24) #xC57A0000)))
(define-fun next_y0 () Float32 (fadd pos_y0 (fdiv vel_y_jump ((_ to_fp 8 24) #x40800000))))
(define-fun y_s16 () Float32 (cast_s16_f32 next_y0))
(declare-const floor_h_bv (_ BitVec 32))
(define-fun floor_h () Float32 ((_ to_fp 8 24) floor_h_bv))
(assert (in_range floor_h ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq floor_h (fadd y_s16 ((_ to_fp 8 24) #x429C0000))))
(assert (fp.leq next_y0 floor_h))
(assert (fp.geq (fsub floor_h pos_y0) ((_ to_fp 8 24) #x453B8000)))
(check-sat)
