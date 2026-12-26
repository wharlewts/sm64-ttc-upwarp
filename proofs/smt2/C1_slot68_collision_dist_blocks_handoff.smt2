; SM64 (JP) Tick Tock Clock — Upper Elevator (Slot 68) oCollisionDistance Handoff Closure (C1)
; Expected verdict: unsat
; Proves in exact VR4300i IEEE-754 binary32 (FCSR.FS=1 FTZ, RNE) that no frame-start Mario
; position (mx, my, mz) satisfying bhvTTCElevator's load_object_collision_model() gate
; (oDistanceToMario < oCollisionDistance = 400.0f, data/behavior_data.c:5527 & surface_load.c:775)
; can step unobstructed quarter-step 0 at |forwardVel| >= 3000.0f (q = |forwardVel|/4 >= 750.0f)
; and land inside Slot 68's exact 45-deg-rotated collision footprint (ttc_seg7_collision_clock_platform,
; 511 x 255 rotated 45 deg, exact max center-to-vertex radius 286.819u, bounded by R = 286.88u).
; Euclidean bound: max dist2D(M, P) < 400.0 + 286.88 = 686.88 < 750.0.
; Scope note: covers unobstructed qstep 0 at |fv| >= 3000.0f (e.g., all >= 3,429.4u ceiling-pin
; breakouts from static y=900 / dyn_slot8 under ceiling #700/#708); lower placed speeds
; |fv| in [1175, 2747] are excluded separately by non-pinning backward-cone geometry.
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

(define-fun fdiv ((a Float32) (b Float32)) Float32
  (ftz32 (fp.div RNE (ftz32 a) (ftz32 b))))

(define-fun is_finite ((x Float32)) Bool
  (and (not (fp.isNaN x)) (not (fp.isInfinite x))))

(define-fun in_range ((x Float32) (lo Float32) (hi Float32)) Bool
  (and (is_finite x) (fp.geq x lo) (fp.leq x hi)))

; Constants (exact IEEE-754 binary32 hex)
; cx = -1179.0f (#xC4936000), cz = 1413.0f (#x44B0A000)
; footprint_rad = 286.88f (#x438F70A4), footprint_rad_sq = 82300.1328125f (#x47A0BC11)
; col_dist_sq = 160000.0f (#x481C4000)
; min_qstep = 750.0f (#x443B8000), max_qstep = 100000.0f (#x47C35000)
(define-fun cx () Float32 ((_ to_fp 8 24) #xC4936000))
(define-fun cz () Float32 ((_ to_fp 8 24) #x44B0A000))
(define-fun footprint_rad () Float32 ((_ to_fp 8 24) #x438F70A4))
(define-fun footprint_rad_sq () Float32 ((_ to_fp 8 24) #x47A0BC11))
(define-fun col_dist_sq () Float32 ((_ to_fp 8 24) #x481C4000))

; Frame-start relative coordinates dx = mx - cx, dz = mz - cz (since dy^2 >= 0, dx^2 + dz^2 < 400^2)
(declare-const dx_bv (_ BitVec 32))
(declare-const dz_bv (_ BitVec 32))
(declare-const q_bv (_ BitVec 32))
(declare-const ux_bv (_ BitVec 32))
(declare-const uz_bv (_ BitVec 32))

(define-fun dx () Float32 ((_ to_fp 8 24) dx_bv))
(define-fun dz () Float32 ((_ to_fp 8 24) dz_bv))
(define-fun q  () Float32 ((_ to_fp 8 24) q_bv))
(define-fun ux () Float32 ((_ to_fp 8 24) ux_bv))
(define-fun uz () Float32 ((_ to_fp 8 24) uz_bv))

; Mario starts inside bhvTTCElevator's oCollisionDistance = 400.0f ball (so dx^2 + dz^2 < 160000.0f)
(assert (in_range dx ((_ to_fp 8 24) #xC3C80000) ((_ to_fp 8 24) #x43C80000)))
(assert (in_range dz ((_ to_fp 8 24) #xC3C80000) ((_ to_fp 8 24) #x43C80000)))
(assert (fp.lt (fadd (fmul dx dx) (fmul dz dz)) col_dist_sq))

; Quarter-step magnitude q = |forwardVel| / 4 >= 750.0f (|forwardVel| >= 3000.0f, capped below overflow)
(assert (in_range q ((_ to_fp 8 24) #x443B8000) ((_ to_fp 8 24) #x47C35000)))

; Unit direction vector from SM64 gSineTable: ux^2 + uz^2 in [0.999, 1.001]
(assert (in_range ux ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))
(assert (in_range uz ((_ to_fp 8 24) #xBF800000) ((_ to_fp 8 24) #x3F800000)))
(define-fun u_norm_sq () Float32 (fadd (fmul ux ux) (fmul uz uz)))
(assert (in_range u_norm_sq ((_ to_fp 8 24) #x3F7FBE77) ((_ to_fp 8 24) #x3F8020C5)))

; Position after quarter-step 0 relative to Slot 68 center
(define-fun nx_rel () Float32 (fadd dx (fmul q ux)))
(define-fun nz_rel () Float32 (fadd dz (fmul q uz)))

; Can quarter-step 0 land inside Slot 68's conservative bounding disc (R = 286.88u > 286.819u exact)?
(assert (in_range nx_rel (fp.neg footprint_rad) footprint_rad))
(assert (in_range nz_rel (fp.neg footprint_rad) footprint_rad))
(assert (fp.leq (fadd (fmul nx_rel nx_rel) (fmul nz_rel nz_rel)) footprint_rad_sq))

(check-sat)
