; SM64 (JP) Tick Tock Clock — Static SURFACE_DEATH_PLANE complete coverage (P1)
; Expected verdict: unsat
; Proves zero (s16, s16) holes exist anywhere in [-2252, +2253]^2 across both death-plane
; triangles, including diagonal seam and spatial partition cell boundaries.
(set-logic QF_BV)
(declare-const x16 (_ BitVec 16))
(declare-const z16 (_ BitVec 16))
(define-fun x32 () (_ BitVec 32) ((_ sign_extend 16) x16))
(define-fun z32 () (_ BitVec 32) ((_ sign_extend 16) z16))
(define-fun in_world () Bool
  (and (bvsgt x32 #xffffe000) (bvslt x32 #x00002000)
       (bvsgt z32 #xffffe000) (bvslt z32 #x00002000)))
(define-fun cellX () (_ BitVec 32)
  (bvand (bvsdiv (bvadd x32 #x00002000) #x00000400) #x0000000f))
(define-fun cellZ () (_ BitVec 32)
  (bvand (bvsdiv (bvadd z32 #x00002000) #x00000400) #x0000000f))
(define-fun hit_T0 () Bool (and (and (bvsge cellX #x00000005) (bvsle cellX #x0000000a) (bvsge cellZ #x00000005) (bvsle cellZ #x0000000a)) (and (bvsge (bvsub (bvmul (bvsub #xfffff734 z32) #xffffee67) (bvmul (bvsub #x000008cd x32) #x00001199)) #x00000000) (bvsge (bvsub (bvmul (bvsub #x000008cd z32) #x00001199) (bvmul (bvsub #xfffff734 x32) #x00000000)) #x00000000) (bvsge (bvsub (bvmul (bvsub #x000008cd z32) #x00000000) (bvmul (bvsub #x000008cd x32) #xffffee67)) #x00000000))))
(define-fun hit_T1 () Bool (and (and (bvsge cellX #x00000005) (bvsle cellX #x0000000a) (bvsge cellZ #x00000005) (bvsle cellZ #x0000000a)) (and (bvsge (bvsub (bvmul (bvsub #xfffff734 z32) #xffffee67) (bvmul (bvsub #x000008cd x32) #x00000000)) #x00000000) (bvsge (bvsub (bvmul (bvsub #xfffff734 z32) #x00000000) (bvmul (bvsub #xfffff734 x32) #x00001199)) #x00000000) (bvsge (bvsub (bvmul (bvsub #x000008cd z32) #x00001199) (bvmul (bvsub #xfffff734 x32) #xffffee67)) #x00000000))))
(define-fun in_dp_box () Bool
  (and (bvsge x32 #xfffff734) (bvsle x32 #x000008cd)
       (bvsge z32 #xfffff734) (bvsle z32 #x000008cd)))

(assert in_world)
(assert in_dp_box)
(assert (not (or hit_T0 hit_T1)))
(check-sat)
