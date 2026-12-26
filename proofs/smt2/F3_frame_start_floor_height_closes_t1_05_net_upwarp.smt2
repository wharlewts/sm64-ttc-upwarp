; SM64 (JP) Tick Tock Clock — Net 1-frame floorHeight snap bound (F3)
; Expected verdict: sat (at exact 79.0f via IEEE-754 RNE rounding of 78.0f - (-0.99999994f))
; Models frame-start floorHeight <= (s16)pos_start + 78.0f with no mid-frame raise;
; demonstrates exact boundary at +79.0f (strictly < +79.0001f, far below +3155.25).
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
(declare-const fh_bv (_ BitVec 32))
(declare-const drop_bv (_ BitVec 32))
(define-fun pos_start () Float32 ((_ to_fp 8 24) pos_start_bv))
(define-fun fh () Float32 ((_ to_fp 8 24) fh_bv))
(define-fun drop () Float32 ((_ to_fp 8 24) drop_bv))
(assert (in_range pos_start ((_ to_fp 8 24) #xC5838000) ((_ to_fp 8 24) #x45DC5800)))
(assert (in_range fh ((_ to_fp 8 24) #xC5FFF800) ((_ to_fp 8 24) #x45DC5800)))
(assert (fp.leq fh (fadd (cast_s16_f32 pos_start) ((_ to_fp 8 24) #x429C0000))))
(assert (in_range drop ((_ to_fp 8 24) #x00000000) ((_ to_fp 8 24) #x43FA0000)))
(define-fun pos_sub () Float32 (fsub pos_start drop))
(define-fun pos_after_snap () Float32 fh)
(assert (fp.geq (fsub pos_after_snap pos_start) ((_ to_fp 8 24) #x429E0000)))
(check-sat)
