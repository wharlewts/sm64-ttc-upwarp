; SM64 (JP) Tick Tock Clock — Top Thwomp (Slot 116) Collision-Distance & Base-Platform Handoff Closure (C6)
; Expected verdict: unsat
; Proves in exact VR4300i IEEE-754 binary32 (FCSR.FS=1 FTZ, RNE) two geometric handoff closures
; for Slot 116 (bhvThwomp, levels/ttc/script.c:20 at (1919, 6191, 1919), yaw = 225 deg,
; SCALE(0, 140) = 1.4f, oCollisionDistance = 1000.0f default from src/game/spawn_object.c:272,
; surface_load.c:775).
; All 20 scaled collision vertices in actors/thwomp/collision.inc.c rotated by 225 deg lie
; strictly inside the octagonal enclosure:
;   |nx_rel| <= 261.0f, |nz_rel| <= 261.0f, |nx_rel + nz_rel| <= 311.0f, |nx_rel - nz_rel| <= 311.0f
; (exact vertex maxima: |x| <= 260.36, |z| <= 259.37, |x+-z| <= 310.84).
; Every point inside the oCollisionDistance = 1000.0f disk (dx^2 + dz^2 < 1000.0f^2) lies inside
; the sound octagonal superset |dx| <= 1000.0f, |dz| <= 1000.0f, |dx+-dz| <= 1414.22f, and every
; SM64 unit vector (ux^2 + uz^2 >= 0.999) satisfies the exact 8-direction projection bound
; |ux| >= 0.9234f \/ |uz| >= 0.9234f \/ |ux+uz| >= 1.3058f \/ |ux-uz| >= 1.3058f (cos 22.5 deg).
;   Clause 1 (Full oCollisionDistance = 1000.0f loading ball):
;     NO quarter-step 0 at |forwardVel| >= 5468.0f (q = |forwardVel|/4 >= 1367.0f) can land
;     inside Slot 116's collision enclosure, closing direct handoffs from all >5468 TTC
;     ceiling-pin sources (Slot 42: 10,581.7; Slot 30: 5,813.9; Slot 6: 5,633.9; Slot 7: 5,608.3).
;   Clause 2 (Thwomp base platform y = 6191, static floor [1629, 2208]^2 => dx, dz in [-290, +289]):
;     Even at the exact placed Slot 116 runaway cliff |forwardVel| >= 4000.0f (q >= 1000.0f),
;     NO quarter-step 0 from the base platform can land inside Slot 116's collision enclosure.
(set-logic QF_BVFP)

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

(define-fun is_finite ((x Float32)) Bool
  (and (not (fp.isNaN x)) (not (fp.isInfinite x))))

(define-fun in_range ((x Float32) (lo Float32) (hi Float32)) Bool
  (and (is_finite x) (fp.geq x lo) (fp.leq x hi)))

(define-fun abs_ge ((x Float32) (b Float32)) Bool
  (or (fp.geq x b) (fp.leq x (fp.neg b))))

(define-fun abs_le ((x Float32) (b Float32)) Bool
  (in_range x (fp.neg b) b))

; Exact IEEE-754 binary32 constants
(define-fun c_1000   () Float32 ((_ to_fp 8 24) #x447A0000)) ; 1000.0f
(define-fun c_1414   () Float32 ((_ to_fp 8 24) #x44B0C70A)) ; 1414.22f
(define-fun c_261    () Float32 ((_ to_fp 8 24) #x43828000)) ; 261.0f
(define-fun c_311    () Float32 ((_ to_fp 8 24) #x439B8000)) ; 311.0f
(define-fun c_1367   () Float32 ((_ to_fp 8 24) #x44AAE000)) ; 1367.0f
(define-fun c_100000 () Float32 ((_ to_fp 8 24) #x47C35000)) ; 100000.0f
(define-fun c_cos225 () Float32 ((_ to_fp 8 24) #x3F6C63F1)) ; 0.9234f
(define-fun c_diag   () Float32 ((_ to_fp 8 24) #x3FA72474)) ; 1.3058f

(declare-const dx_bv (_ BitVec 32))
(declare-const dz_bv (_ BitVec 32))
(declare-const q_bv  (_ BitVec 32))
(declare-const ux_bv (_ BitVec 32))
(declare-const uz_bv (_ BitVec 32))

(define-fun dx () Float32 ((_ to_fp 8 24) dx_bv))
(define-fun dz () Float32 ((_ to_fp 8 24) dz_bv))
(define-fun q  () Float32 ((_ to_fp 8 24) q_bv))
(define-fun ux () Float32 ((_ to_fp 8 24) ux_bv))
(define-fun uz () Float32 ((_ to_fp 8 24) uz_bv))

; Sound octagonal projection of unit vector (ux^2 + uz^2 in [0.999, 1.001])
(assert (in_range ux ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))
(assert (in_range uz ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))
(assert (or
  (abs_ge ux c_cos225)
  (abs_ge uz c_cos225)
  (abs_ge (fadd ux uz) c_diag)
  (abs_ge (fsub ux uz) c_diag)))

; Clause 1: Sound octagonal superset of oCollisionDistance = 1000.0f disk, q >= 1367 (|fv| >= 5468)
(define-fun clause1_premise () Bool
  (and
    (abs_le dx c_1000)
    (abs_le dz c_1000)
    (abs_le (fadd dx dz) c_1414)
    (abs_le (fsub dx dz) c_1414)
    (in_range q c_1367 c_100000)))

; Clause 2: Exact base platform [1629, 2208]^2 => dx, dz in [-290, +289], q >= 1000 (|fv| >= 4000)
(define-fun clause2_premise () Bool
  (and
    (in_range dx ((_ to_fp 8 24) #xC3910000) ((_ to_fp 8 24) #x43908000))
    (in_range dz ((_ to_fp 8 24) #xC3910000) ((_ to_fp 8 24) #x43908000))
    (in_range q c_1000 c_100000)))

(assert (or clause1_premise clause2_premise))

; Position after quarter-step 0 relative to Slot 116 center (1919, 1919)
(define-fun nx_rel () Float32 (fadd dx (fmul q ux)))
(define-fun nz_rel () Float32 (fadd dz (fmul q uz)))

; Can quarter-step 0 land inside Top Thwomp's scaled collision octagon?
(assert (abs_le nx_rel c_261))
(assert (abs_le nz_rel c_261))
(assert (abs_le (fadd nx_rel nz_rel) c_311))
(assert (abs_le (fsub nx_rel nz_rel) c_311))

(check-sat)
