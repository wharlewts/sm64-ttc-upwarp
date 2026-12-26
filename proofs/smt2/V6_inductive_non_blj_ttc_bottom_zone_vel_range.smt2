; SM64 (JP) Tick Tock Clock — Non-BLJ TTC bottom-zone vel[1] inductive bound (V6)
; Expected verdict: unsat
; In TTC bottom zone (y in [-4300, -2800], no Heave-Ho) with non-BLJ forwardVel in [-48, +48],
; all reachable vel[1] writers inductively preserve vel[1] in [-75.0f, +69.0f].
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

(declare-const vy_bv (_ BitVec 32))
(declare-const fvel_bv (_ BitVec 32))
(declare-const sin_bv (_ BitVec 32))
(declare-const heav_bv (_ BitVec 32))
(declare-const grav_blown_bv (_ BitVec 32))
(declare-const wind_off_bv (_ BitVec 32))
(declare-const whirl_dist_bv (_ BitVec 32))
(declare-const buoy_bv (_ BitVec 32))
(declare-const squish Bool)
(declare-const op (_ BitVec 5))
(define-fun vy () Float32 ((_ to_fp 8 24) vy_bv))
(define-fun fvel () Float32 ((_ to_fp 8 24) fvel_bv))
(define-fun sinv () Float32 ((_ to_fp 8 24) sin_bv))
(define-fun heav () Float32 ((_ to_fp 8 24) heav_bv))
(define-fun gblown () Float32 ((_ to_fp 8 24) grav_blown_bv))
(define-fun woff () Float32 ((_ to_fp 8 24) wind_off_bv))
(define-fun wdist () Float32 ((_ to_fp 8 24) whirl_dist_bv))
(define-fun buoy () Float32 ((_ to_fp 8 24) buoy_bv))
(assert (in_range vy ((_ to_fp 8 24) #xC2960000) ((_ to_fp 8 24) #x428A0000)))
(assert (in_range fvel ((_ to_fp 8 24) #xC2400000) ((_ to_fp 8 24) #x42400000)))
(assert (in_range sinv ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))
(assert (in_range heav ((_ to_fp 8 24) #x3DAAAAAB) ((_ to_fp 8 24) #x3F800000)))
(assert (in_range gblown ((_ to_fp 8 24) #x00000000) ((_ to_fp 8 24) #x40800000)))
(assert (in_range woff ((_ to_fp 8 24) #xC53B8000) ((_ to_fp 8 24) #x44FA0000)))
(assert (in_range wdist ((_ to_fp 8 24) #x00000000) ((_ to_fp 8 24) #x457A0000)))
(assert (in_range buoy ((_ to_fp 8 24) #xC1900000) ((_ to_fp 8 24) #x3FC00000)))
(assert (bvult op (_ bv12 5)))
(define-fun w_0_fspeed_42.0_0.25 () Float32 (ite squish (fmul (fadd ((_ to_fp 8 24) #x42280000) (fmul fvel ((_ to_fp 8 24) #x3E800000))) ((_ to_fp 8 24) #x3F000000)) (fadd ((_ to_fp 8 24) #x42280000) (fmul fvel ((_ to_fp 8 24) #x3E800000)))))
(define-fun w_1_fspeed_52.0_0.25 () Float32 (ite squish (fmul (fadd ((_ to_fp 8 24) #x42500000) (fmul fvel ((_ to_fp 8 24) #x3E800000))) ((_ to_fp 8 24) #x3F000000)) (fadd ((_ to_fp 8 24) #x42500000) (fmul fvel ((_ to_fp 8 24) #x3E800000)))))
(define-fun w_2_fspeed_69.0_0.0 () Float32 (ite squish (fmul (fadd ((_ to_fp 8 24) #x428A0000) (fmul fvel ((_ to_fp 8 24) #x00000000))) ((_ to_fp 8 24) #x3F000000)) (fadd ((_ to_fp 8 24) #x428A0000) (fmul fvel ((_ to_fp 8 24) #x00000000)))))
(define-fun w_3_fspeed_62.0_0.0 () Float32 (ite squish (fmul (fadd ((_ to_fp 8 24) #x42780000) (fmul fvel ((_ to_fp 8 24) #x00000000))) ((_ to_fp 8 24) #x3F000000)) (fadd ((_ to_fp 8 24) #x42780000) (fmul fvel ((_ to_fp 8 24) #x00000000)))))
(define-fun w_4_fspeed_30.0_0.0 () Float32 (ite squish (fmul (fadd ((_ to_fp 8 24) #x41F00000) (fmul fvel ((_ to_fp 8 24) #x00000000))) ((_ to_fp 8 24) #x3F000000)) (fadd ((_ to_fp 8 24) #x41F00000) (fmul fvel ((_ to_fp 8 24) #x00000000)))))
(define-fun w_5_const_max () Float32 ((_ to_fp 8 24) #x42500000))
(define-fun w_6_const_min () Float32 ((_ to_fp 8 24) #xC2480000))
(define-fun w_7_grav_std () Float32 (let ((t (fsub vy ((_ to_fp 8 24) #x40800000)))) (ite (fp.lt t ((_ to_fp 8 24) #xC2960000)) ((_ to_fp 8 24) #xC2960000) t)))
(define-fun w_8_grav_lj () Float32 (let ((t (fsub vy ((_ to_fp 8 24) #x40000000)))) (ite (fp.lt t ((_ to_fp 8 24) #xC2960000)) ((_ to_fp 8 24) #xC2960000) t)))
(define-fun w_9_grav_star () Float32 (let ((t (fsub vy ((_ to_fp 8 24) #x404CCCCD)))) (ite (fp.lt t ((_ to_fp 8 24) #xC2820000)) ((_ to_fp 8 24) #xC2820000) t)))
(define-fun w_10_grav_ascent_div4 () Float32 (ite (fp.gt vy ((_ to_fp 8 24) #x41A00000)) (fdiv vy ((_ to_fp 8 24) #x40800000)) vy))
(define-fun w_11_bounce_neg_half () Float32 (ite (fp.lt vy ((_ to_fp 8 24) #x00000000)) (fdiv (fp.neg vy) ((_ to_fp 8 24) #x40000000)) vy))
(define-fun vy_next () Float32 (ite (= op (_ bv0 5)) w_0_fspeed_42.0_0.25 (ite (= op (_ bv1 5)) w_1_fspeed_52.0_0.25 (ite (= op (_ bv2 5)) w_2_fspeed_69.0_0.0 (ite (= op (_ bv3 5)) w_3_fspeed_62.0_0.0 (ite (= op (_ bv4 5)) w_4_fspeed_30.0_0.0 (ite (= op (_ bv5 5)) w_5_const_max (ite (= op (_ bv6 5)) w_6_const_min (ite (= op (_ bv7 5)) w_7_grav_std (ite (= op (_ bv8 5)) w_8_grav_lj (ite (= op (_ bv9 5)) w_9_grav_star (ite (= op (_ bv10 5)) w_10_grav_ascent_div4 (ite (= op (_ bv11 5)) w_11_bounce_neg_half vy)))))))))))))
(assert (not (in_range vy_next ((_ to_fp 8 24) #xC2960000) ((_ to_fp 8 24) #x428A0000))))
(check-sat)
