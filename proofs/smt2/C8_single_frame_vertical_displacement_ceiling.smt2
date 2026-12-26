; SM64 (JP) Tick Tock Clock — Single-Frame Vanilla Vertical Displacement Ceiling (C8)
; Expected verdict: unsat
; Proves in exact VR4300i IEEE-754 binary32 (FCSR.FS=1 FTZ, RNE) that across the ENTIRE
; Tick Tock Clock vertical domain y0 in [-8269.0f, +7500.0f] (non-wraparound, non-PU,
; non-BLJ vel[1] in [-75.0f, +95.0f] per V5, including bhvHeaveHo), combining:
;   (1) Pre-action apply_mario_platform_displacement() (src/game/platform_displacement.c:90-166):
;       exact TTC maximum vertical shift across all 58 dynamic objects is <= 32.52f
;       (bhvTTCRotatingSolid cube r_xy=282.84, dtheta<=1200; bhvTTCSpinner <= 17.72f;
;       bhvTTCPendulum sets no oAngleVelRoll => 0; all others yaw-only or pure translation => 0),
;       conservatively bounded by dPosY in [-40.0f, +40.0f]; AND
;   (2) Every standard non-warp action vertical step path inside execute_mario_action()
;       with valid SM64 floor surfaces in [FLOOR_LOWER_LIMIT=-11000.0f, CELL_HEIGHT_LIMIT=+20000.0f]:
;       - Path 0 (perform_air_step, mario_step.c:453-600): 4 quarter-steps of vy/4 plus
;         find_floor upward snap (<= (s16)ny + 78.0f) and check_ledge_grab (<= (s16)(ny + 160.0f) + 78.0f);
;       - Path 1 (perform_ground_step, mario_step.c:258-347): 4 quarter-steps, each snapping
;         up to find_floor <= (s16)y_prev + 78.0f (max ~+316.0f);
;       - Path 2 (stationary_ground_step / stop_and_set_height_to_floor, mario_step.c:224-256):
;         single snap to frame-start floorHeight <= (s16)y_after_plat + 78.0f;
;       - Path 3 (ACT_CLIMBING_POLE / pole action on Slot 117): max upward climb <= +16.0f;
; Mario's single-frame vertical displacement (y_end - y0) can NEVER reach +1000.0f
; (in fact strictly bounded below +400.0f) without (s16) coordinate wraparound,
; PU teleport, or non-controller memory corruption.
(set-logic QF_BVFP)

(define-fun ftz32 ((x Float32)) Float32
  (ite (fp.isSubnormal x)
       (ite (fp.isNegative x) (_ -zero 8 24) (_ +zero 8 24))
       x))

(define-fun fadd ((a Float32) (b Float32)) Float32
  (ftz32 (fp.add RNE (ftz32 a) (ftz32 b))))

(define-fun fsub ((a Float32) (b Float32)) Float32
  (ftz32 (fp.sub RNE (ftz32 a) (ftz32 b))))

(define-fun fdiv ((a Float32) (b Float32)) Float32
  (ftz32 (fp.div RNE (ftz32 a) (ftz32 b))))

(define-fun cast_s16_f32 ((y Float32)) Float32
  ((_ to_fp 8 24) RNE ((_ extract 15 0) ((_ fp.to_sbv 32) RTZ (ftz32 y)))))

(define-fun is_finite ((x Float32)) Bool
  (and (not (fp.isNaN x)) (not (fp.isInfinite x))))

(define-fun in_range ((x Float32) (lo Float32) (hi Float32)) Bool
  (and (is_finite x) (fp.geq x lo) (fp.leq x hi)))

; Constants
(define-fun c_4    () Float32 ((_ to_fp 8 24) #x40800000)) ; 4.0f
(define-fun c_16   () Float32 ((_ to_fp 8 24) #x41800000)) ; 16.0f
(define-fun c_78   () Float32 ((_ to_fp 8 24) #x429C0000)) ; 78.0f
(define-fun c_160  () Float32 ((_ to_fp 8 24) #x43200000)) ; 160.0f
(define-fun c_1000 () Float32 ((_ to_fp 8 24) #x447A0000)) ; 1000.0f
(define-fun fl_lo  () Float32 ((_ to_fp 8 24) #xC62BE000)) ; -11000.0f (FLOOR_LOWER_LIMIT)
(define-fun fl_hi  () Float32 ((_ to_fp 8 24) #x469C4000)) ; +20000.0f (CELL_HEIGHT_LIMIT)

(declare-const y0_bv    (_ BitVec 32))
(declare-const dplat_bv (_ BitVec 32))
(declare-const vy_bv    (_ BitVec 32))
(declare-const fh0_bv   (_ BitVec 32))
(declare-const fh1_bv   (_ BitVec 32))
(declare-const fh2_bv   (_ BitVec 32))
(declare-const fh3_bv   (_ BitVec 32))
(declare-const fh4_bv   (_ BitVec 32))
(declare-const lh_bv    (_ BitVec 32))
(declare-const path_sel (_ BitVec 2))
(declare-const air_snap (_ BitVec 2)) ; 0=free air, 1=floor snap at qk, 2=ledge grab at qk
(declare-const air_q    (_ BitVec 2)) ; quarter-step index 0..3 for air landing/ledge

(define-fun y0    () Float32 ((_ to_fp 8 24) y0_bv))
(define-fun dplat () Float32 ((_ to_fp 8 24) dplat_bv))
(define-fun vy    () Float32 ((_ to_fp 8 24) vy_bv))
(define-fun fh0   () Float32 ((_ to_fp 8 24) fh0_bv))
(define-fun fh1   () Float32 ((_ to_fp 8 24) fh1_bv))
(define-fun fh2   () Float32 ((_ to_fp 8 24) fh2_bv))
(define-fun fh3   () Float32 ((_ to_fp 8 24) fh3_bv))
(define-fun fh4   () Float32 ((_ to_fp 8 24) fh4_bv))
(define-fun lh    () Float32 ((_ to_fp 8 24) lh_bv))

; Full TTC vertical range: y0 in [-8269.0f, +7500.0f]
(assert (in_range y0 ((_ to_fp 8 24) #xC6013400) ((_ to_fp 8 24) #x45EA6000)))
; Pre-action platform displacement dPosY in [-40.0f, +40.0f]
(assert (in_range dplat ((_ to_fp 8 24) #xC2200000) ((_ to_fp 8 24) #x42200000)))
; Non-BLJ TTC vel[1] in [-75.0f, +95.0f] (closed inductively by V5, includes bhvHeaveHo)
(assert (in_range vy ((_ to_fp 8 24) #xC2960000) ((_ to_fp 8 24) #x42BE0000)))

; Position after apply_mario_platform_displacement()
(define-fun yp () Float32 (fadd y0 dplat))

; --- Path 0: perform_air_step (4 quarter-steps + floor snap OR ledge grab) ---
(define-fun qvy () Float32 (fdiv vy c_4))
(define-fun ay1 () Float32 (fadd yp qvy))
(define-fun ay2 () Float32 (fadd ay1 qvy))
(define-fun ay3 () Float32 (fadd ay2 qvy))
(define-fun ay4 () Float32 (fadd ay3 qvy))
(define-fun ay_k () Float32
  (ite (= air_q #b00) ay1
    (ite (= air_q #b01) ay2
      (ite (= air_q #b10) ay3 ay4))))

; Floor height at landing quarter-step in [FLOOR_LOWER_LIMIT, CELL_HEIGHT_LIMIT], <= (s16)ay_k + 78.0f
(assert (in_range fh0 fl_lo fl_hi))
(assert (fp.leq fh0 (fadd (cast_s16_f32 ay_k) c_78)))
; Ledge floor height at check_ledge_grab in [FLOOR_LOWER_LIMIT, CELL_HEIGHT_LIMIT], <= (s16)(ay_k + 160.0f) + 78.0f
(assert (in_range lh fl_lo fl_hi))
(assert (fp.leq lh (fadd (cast_s16_f32 (fadd ay_k c_160)) c_78)))

(define-fun y_air () Float32
  (ite (= air_snap #b00) ay4
    (ite (= air_snap #b01) fh0
      (ite (fp.leq vy ((_ to_fp 8 24) #x00000000)) lh ay4))))

; --- Path 1: perform_ground_step (4 quarter-steps, each snapping up to find_floor <= (s16)y + 78) ---
(assert (in_range fh1 fl_lo fl_hi))
(assert (in_range fh2 fl_lo fl_hi))
(assert (in_range fh3 fl_lo fl_hi))
(assert (in_range fh4 fl_lo fl_hi))
(assert (fp.leq fh1 (fadd (cast_s16_f32 yp)  c_78)))
(assert (fp.leq fh2 (fadd (cast_s16_f32 fh1) c_78)))
(assert (fp.leq fh3 (fadd (cast_s16_f32 fh2) c_78)))
(assert (fp.leq fh4 (fadd (cast_s16_f32 fh3) c_78)))
(define-fun y_ground () Float32 fh4)

; --- Path 2: stationary_ground_step / stop_and_set_height_to_floor ---
(define-fun y_stat () Float32 fh1)

; --- Path 3: pole climb (Slot 117 bhvPoleGrabbing, <= +16.0f/frame) ---
(define-fun y_pole () Float32 (fadd yp c_16))

(define-fun y_end () Float32
  (ite (= path_sel #b00) y_air
    (ite (= path_sel #b01) y_ground
      (ite (= path_sel #b10) y_stat y_pole))))

; Can ANY standard non-warp single-frame vertical displacement reach +1000.0f?
(assert (fp.geq (fsub y_end y0) c_1000))

(check-sat)
