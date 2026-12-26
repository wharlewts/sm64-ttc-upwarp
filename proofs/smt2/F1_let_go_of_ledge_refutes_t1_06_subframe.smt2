; SM64 (JP) Tick Tock Clock — Sub-frame floorHeight staleness witness (F1)
; Expected verdict: sat
; Models act_ledge_grab -> let_go_of_ledge -> ACT_SOFT_BONK inside execute_mario_action,
; showing m->floorHeight - m->pos[1] can exceed +78.0f mid-frame.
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

(declare-const pos_start_bv (_ BitVec 32))
(define-fun pos_start () Float32 ((_ to_fp 8 24) pos_start_bv))
(assert (in_range pos_start ((_ to_fp 8 24) #xC5838000) ((_ to_fp 8 24) #xC52F0000)))
(define-fun fh () Float32 pos_start)
(define-fun pos_subframe () Float32 (fsub pos_start ((_ to_fp 8 24) #x42C80000)))
(assert (fp.gt fh (fadd (cast_s16_f32 pos_subframe) ((_ to_fp 8 24) #x429C0000))))
(check-sat)
