; SM64 (JP) Tick Tock Clock — Sharp upper bound for non-BLJ bottom-zone 1-frame air step (V8b)
; Expected verdict: unsat
; With non-BLJ bottom-zone vel[1] in [-75, +69], 1-frame perform_air_step cannot reach dy >= +274.0f.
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

(declare-const pos_y0_bv (_ BitVec 32))
(declare-const vel_y0_bv (_ BitVec 32))
(declare-const m_fh0_bv (_ BitVec 32))
(define-fun pos_y0 () Float32 ((_ to_fp 8 24) pos_y0_bv))
(define-fun vel_y0 () Float32 ((_ to_fp 8 24) vel_y0_bv))
(define-fun m_fh0 () Float32 ((_ to_fp 8 24) m_fh0_bv))
(assert (in_range pos_y0 ((_ to_fp 8 24) #xC5838000) ((_ to_fp 8 24) #xC52F0000)))
(assert (in_range vel_y0 ((_ to_fp 8 24) #xC2960000) ((_ to_fp 8 24) #x428A0000)))
(assert (in_range m_fh0 ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq m_fh0 (fadd (cast_s16_f32 pos_y0) ((_ to_fp 8 24) #x429C0000))))
(declare-const q0_fnull Bool)
(declare-const q0_fh_bv (_ BitVec 32))
(declare-const q0_ch_bv (_ BitVec 32))
(declare-const q0_ledge_try Bool)
(declare-const q0_lh_bv (_ BitVec 32))
(define-fun q0_fh () Float32 ((_ to_fp 8 24) q0_fh_bv))
(define-fun q0_ch () Float32 ((_ to_fp 8 24) q0_ch_bv))
(define-fun q0_lh () Float32 ((_ to_fp 8 24) q0_lh_bv))
(define-fun q0_ny () Float32 (fadd pos_y0 (fdiv vel_y0 ((_ to_fp 8 24) #x40800000))))
(assert (in_range q0_fh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq q0_fh (fadd (cast_s16_f32 q0_ny) ((_ to_fp 8 24) #x429C0000))))
(assert (or (in_range q0_ch ((_ to_fp 8 24) #xC5A7A800) ((_ to_fp 8 24) #x46000000)) (= q0_ch ((_ to_fp 8 24) #x469C4000))))
(assert (in_range q0_lh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq q0_lh (fadd (cast_s16_f32 (fadd q0_ny ((_ to_fp 8 24) #x43200000))) ((_ to_fp 8 24) #x429C0000))))
(define-fun q0_land_null () Bool (and q0_fnull (fp.leq q0_ny m_fh0)))
(define-fun q0_land_norm () Bool (and (not q0_fnull) (fp.leq q0_ny q0_fh)))
(define-fun q0_ceil_hit () Bool (and (not q0_fnull) (not q0_land_norm) (fp.gt (fadd q0_ny ((_ to_fp 8 24) #x43200000)) q0_ch)))
(define-fun q0_ceil_up () Bool (and q0_ceil_hit (fp.geq vel_y0 ((_ to_fp 8 24) #x00000000))))
(define-fun q0_ceil_dn_land () Bool (and q0_ceil_hit (fp.lt vel_y0 ((_ to_fp 8 24) #x00000000)) (fp.leq q0_ny m_fh0)))
(define-fun q0_ledge_ok () Bool (and (not q0_fnull) (not q0_land_norm) (not q0_ceil_hit) q0_ledge_try (fp.leq vel_y0 ((_ to_fp 8 24) #x00000000)) (fp.gt (fsub q0_lh q0_ny) ((_ to_fp 8 24) #x42C80000))))
(define-fun py_1 () Float32
  (ite false pos_y0
    (ite q0_land_null m_fh0
      (ite q0_fnull q0_ny
        (ite q0_land_norm q0_fh
          (ite q0_ceil_up pos_y0
            (ite q0_ceil_dn_land m_fh0
              (ite q0_ceil_hit q0_ny
                (ite q0_ledge_ok q0_lh q0_ny)))))))))
(define-fun vy_1 () Float32 (ite false vel_y0 (ite q0_ceil_up ((_ to_fp 8 24) #x00000000) vel_y0)))
(define-fun fh_1 () Float32
  (ite false m_fh0
    (ite q0_fnull m_fh0
      (ite q0_land_norm (ite (fp.gt (fsub q0_ch q0_fh) ((_ to_fp 8 24) #x43200000)) q0_fh m_fh0)
        (ite q0_ceil_hit m_fh0
          (ite q0_ledge_ok q0_lh q0_fh))))))
(define-fun done_1 () Bool (or false q0_land_null q0_land_norm q0_ceil_dn_land q0_ledge_ok))
(declare-const q1_fnull Bool)
(declare-const q1_fh_bv (_ BitVec 32))
(declare-const q1_ch_bv (_ BitVec 32))
(declare-const q1_ledge_try Bool)
(declare-const q1_lh_bv (_ BitVec 32))
(define-fun q1_fh () Float32 ((_ to_fp 8 24) q1_fh_bv))
(define-fun q1_ch () Float32 ((_ to_fp 8 24) q1_ch_bv))
(define-fun q1_lh () Float32 ((_ to_fp 8 24) q1_lh_bv))
(define-fun q1_ny () Float32 (fadd py_1 (fdiv vy_1 ((_ to_fp 8 24) #x40800000))))
(assert (in_range q1_fh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq q1_fh (fadd (cast_s16_f32 q1_ny) ((_ to_fp 8 24) #x429C0000))))
(assert (or (in_range q1_ch ((_ to_fp 8 24) #xC5A7A800) ((_ to_fp 8 24) #x46000000)) (= q1_ch ((_ to_fp 8 24) #x469C4000))))
(assert (in_range q1_lh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq q1_lh (fadd (cast_s16_f32 (fadd q1_ny ((_ to_fp 8 24) #x43200000))) ((_ to_fp 8 24) #x429C0000))))
(define-fun q1_land_null () Bool (and q1_fnull (fp.leq q1_ny fh_1)))
(define-fun q1_land_norm () Bool (and (not q1_fnull) (fp.leq q1_ny q1_fh)))
(define-fun q1_ceil_hit () Bool (and (not q1_fnull) (not q1_land_norm) (fp.gt (fadd q1_ny ((_ to_fp 8 24) #x43200000)) q1_ch)))
(define-fun q1_ceil_up () Bool (and q1_ceil_hit (fp.geq vy_1 ((_ to_fp 8 24) #x00000000))))
(define-fun q1_ceil_dn_land () Bool (and q1_ceil_hit (fp.lt vy_1 ((_ to_fp 8 24) #x00000000)) (fp.leq q1_ny fh_1)))
(define-fun q1_ledge_ok () Bool (and (not q1_fnull) (not q1_land_norm) (not q1_ceil_hit) q1_ledge_try (fp.leq vy_1 ((_ to_fp 8 24) #x00000000)) (fp.gt (fsub q1_lh q1_ny) ((_ to_fp 8 24) #x42C80000))))
(define-fun py_2 () Float32
  (ite done_1 py_1
    (ite q1_land_null fh_1
      (ite q1_fnull q1_ny
        (ite q1_land_norm q1_fh
          (ite q1_ceil_up py_1
            (ite q1_ceil_dn_land fh_1
              (ite q1_ceil_hit q1_ny
                (ite q1_ledge_ok q1_lh q1_ny)))))))))
(define-fun vy_2 () Float32 (ite done_1 vy_1 (ite q1_ceil_up ((_ to_fp 8 24) #x00000000) vy_1)))
(define-fun fh_2 () Float32
  (ite done_1 fh_1
    (ite q1_fnull fh_1
      (ite q1_land_norm (ite (fp.gt (fsub q1_ch q1_fh) ((_ to_fp 8 24) #x43200000)) q1_fh fh_1)
        (ite q1_ceil_hit fh_1
          (ite q1_ledge_ok q1_lh q1_fh))))))
(define-fun done_2 () Bool (or done_1 q1_land_null q1_land_norm q1_ceil_dn_land q1_ledge_ok))
(declare-const q2_fnull Bool)
(declare-const q2_fh_bv (_ BitVec 32))
(declare-const q2_ch_bv (_ BitVec 32))
(declare-const q2_ledge_try Bool)
(declare-const q2_lh_bv (_ BitVec 32))
(define-fun q2_fh () Float32 ((_ to_fp 8 24) q2_fh_bv))
(define-fun q2_ch () Float32 ((_ to_fp 8 24) q2_ch_bv))
(define-fun q2_lh () Float32 ((_ to_fp 8 24) q2_lh_bv))
(define-fun q2_ny () Float32 (fadd py_2 (fdiv vy_2 ((_ to_fp 8 24) #x40800000))))
(assert (in_range q2_fh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq q2_fh (fadd (cast_s16_f32 q2_ny) ((_ to_fp 8 24) #x429C0000))))
(assert (or (in_range q2_ch ((_ to_fp 8 24) #xC5A7A800) ((_ to_fp 8 24) #x46000000)) (= q2_ch ((_ to_fp 8 24) #x469C4000))))
(assert (in_range q2_lh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq q2_lh (fadd (cast_s16_f32 (fadd q2_ny ((_ to_fp 8 24) #x43200000))) ((_ to_fp 8 24) #x429C0000))))
(define-fun q2_land_null () Bool (and q2_fnull (fp.leq q2_ny fh_2)))
(define-fun q2_land_norm () Bool (and (not q2_fnull) (fp.leq q2_ny q2_fh)))
(define-fun q2_ceil_hit () Bool (and (not q2_fnull) (not q2_land_norm) (fp.gt (fadd q2_ny ((_ to_fp 8 24) #x43200000)) q2_ch)))
(define-fun q2_ceil_up () Bool (and q2_ceil_hit (fp.geq vy_2 ((_ to_fp 8 24) #x00000000))))
(define-fun q2_ceil_dn_land () Bool (and q2_ceil_hit (fp.lt vy_2 ((_ to_fp 8 24) #x00000000)) (fp.leq q2_ny fh_2)))
(define-fun q2_ledge_ok () Bool (and (not q2_fnull) (not q2_land_norm) (not q2_ceil_hit) q2_ledge_try (fp.leq vy_2 ((_ to_fp 8 24) #x00000000)) (fp.gt (fsub q2_lh q2_ny) ((_ to_fp 8 24) #x42C80000))))
(define-fun py_3 () Float32
  (ite done_2 py_2
    (ite q2_land_null fh_2
      (ite q2_fnull q2_ny
        (ite q2_land_norm q2_fh
          (ite q2_ceil_up py_2
            (ite q2_ceil_dn_land fh_2
              (ite q2_ceil_hit q2_ny
                (ite q2_ledge_ok q2_lh q2_ny)))))))))
(define-fun vy_3 () Float32 (ite done_2 vy_2 (ite q2_ceil_up ((_ to_fp 8 24) #x00000000) vy_2)))
(define-fun fh_3 () Float32
  (ite done_2 fh_2
    (ite q2_fnull fh_2
      (ite q2_land_norm (ite (fp.gt (fsub q2_ch q2_fh) ((_ to_fp 8 24) #x43200000)) q2_fh fh_2)
        (ite q2_ceil_hit fh_2
          (ite q2_ledge_ok q2_lh q2_fh))))))
(define-fun done_3 () Bool (or done_2 q2_land_null q2_land_norm q2_ceil_dn_land q2_ledge_ok))
(declare-const q3_fnull Bool)
(declare-const q3_fh_bv (_ BitVec 32))
(declare-const q3_ch_bv (_ BitVec 32))
(declare-const q3_ledge_try Bool)
(declare-const q3_lh_bv (_ BitVec 32))
(define-fun q3_fh () Float32 ((_ to_fp 8 24) q3_fh_bv))
(define-fun q3_ch () Float32 ((_ to_fp 8 24) q3_ch_bv))
(define-fun q3_lh () Float32 ((_ to_fp 8 24) q3_lh_bv))
(define-fun q3_ny () Float32 (fadd py_3 (fdiv vy_3 ((_ to_fp 8 24) #x40800000))))
(assert (in_range q3_fh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq q3_fh (fadd (cast_s16_f32 q3_ny) ((_ to_fp 8 24) #x429C0000))))
(assert (or (in_range q3_ch ((_ to_fp 8 24) #xC5A7A800) ((_ to_fp 8 24) #x46000000)) (= q3_ch ((_ to_fp 8 24) #x469C4000))))
(assert (in_range q3_lh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq q3_lh (fadd (cast_s16_f32 (fadd q3_ny ((_ to_fp 8 24) #x43200000))) ((_ to_fp 8 24) #x429C0000))))
(define-fun q3_land_null () Bool (and q3_fnull (fp.leq q3_ny fh_3)))
(define-fun q3_land_norm () Bool (and (not q3_fnull) (fp.leq q3_ny q3_fh)))
(define-fun q3_ceil_hit () Bool (and (not q3_fnull) (not q3_land_norm) (fp.gt (fadd q3_ny ((_ to_fp 8 24) #x43200000)) q3_ch)))
(define-fun q3_ceil_up () Bool (and q3_ceil_hit (fp.geq vy_3 ((_ to_fp 8 24) #x00000000))))
(define-fun q3_ceil_dn_land () Bool (and q3_ceil_hit (fp.lt vy_3 ((_ to_fp 8 24) #x00000000)) (fp.leq q3_ny fh_3)))
(define-fun q3_ledge_ok () Bool (and (not q3_fnull) (not q3_land_norm) (not q3_ceil_hit) q3_ledge_try (fp.leq vy_3 ((_ to_fp 8 24) #x00000000)) (fp.gt (fsub q3_lh q3_ny) ((_ to_fp 8 24) #x42C80000))))
(define-fun py_4 () Float32
  (ite done_3 py_3
    (ite q3_land_null fh_3
      (ite q3_fnull q3_ny
        (ite q3_land_norm q3_fh
          (ite q3_ceil_up py_3
            (ite q3_ceil_dn_land fh_3
              (ite q3_ceil_hit q3_ny
                (ite q3_ledge_ok q3_lh q3_ny)))))))))
(define-fun vy_4 () Float32 (ite done_3 vy_3 (ite q3_ceil_up ((_ to_fp 8 24) #x00000000) vy_3)))
(define-fun fh_4 () Float32
  (ite done_3 fh_3
    (ite q3_fnull fh_3
      (ite q3_land_norm (ite (fp.gt (fsub q3_ch q3_fh) ((_ to_fp 8 24) #x43200000)) q3_fh fh_3)
        (ite q3_ceil_hit fh_3
          (ite q3_ledge_ok q3_lh q3_fh))))))
(define-fun done_4 () Bool (or done_3 q3_land_null q3_land_norm q3_ceil_dn_land q3_ledge_ok))
(assert (fp.geq (fsub py_4 pos_y0) ((_ to_fp 8 24) #x43890000)))
(check-sat)
