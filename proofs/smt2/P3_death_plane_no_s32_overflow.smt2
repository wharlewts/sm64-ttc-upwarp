; SM64 (JP) Tick Tock Clock — No 32-bit signed overflow in death-plane cross products (P3)
; Expected verdict: unsat
; Proves all 6 signed 32-bit edge cross products match exact 64-bit arithmetic over [-8191, +8191]^2.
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

(define-fun x64 () (_ BitVec 64) ((_ sign_extend 48) x16))
(define-fun z64 () (_ BitVec 64) ((_ sign_extend 48) z16))
(assert in_world)
(assert (or (distinct ((_ sign_extend 32) (bvsub (bvmul (bvsub #xfffff734 z32) #xffffee67) (bvmul (bvsub #x000008cd x32) #x00001199))) (bvsub (bvmul (bvsub #xfffffffffffff734 z64) #xffffffffffffee67) (bvmul (bvsub #x00000000000008cd x64) #x0000000000001199))) (distinct ((_ sign_extend 32) (bvsub (bvmul (bvsub #x000008cd z32) #x00001199) (bvmul (bvsub #xfffff734 x32) #x00000000))) (bvsub (bvmul (bvsub #x00000000000008cd z64) #x0000000000001199) (bvmul (bvsub #xfffffffffffff734 x64) #x0000000000000000))) (distinct ((_ sign_extend 32) (bvsub (bvmul (bvsub #x000008cd z32) #x00000000) (bvmul (bvsub #x000008cd x32) #xffffee67))) (bvsub (bvmul (bvsub #x00000000000008cd z64) #x0000000000000000) (bvmul (bvsub #x00000000000008cd x64) #xffffffffffffee67))) (distinct ((_ sign_extend 32) (bvsub (bvmul (bvsub #xfffff734 z32) #xffffee67) (bvmul (bvsub #x000008cd x32) #x00000000))) (bvsub (bvmul (bvsub #xfffffffffffff734 z64) #xffffffffffffee67) (bvmul (bvsub #x00000000000008cd x64) #x0000000000000000))) (distinct ((_ sign_extend 32) (bvsub (bvmul (bvsub #xfffff734 z32) #x00000000) (bvmul (bvsub #xfffff734 x32) #x00001199))) (bvsub (bvmul (bvsub #xfffffffffffff734 z64) #x0000000000000000) (bvmul (bvsub #xfffffffffffff734 x64) #x0000000000001199))) (distinct ((_ sign_extend 32) (bvsub (bvmul (bvsub #x000008cd z32) #x00001199) (bvmul (bvsub #xfffff734 x32) #xffffee67))) (bvsub (bvmul (bvsub #x00000000000008cd z64) #x0000000000001199) (bvmul (bvsub #xfffffffffffff734 x64) #xffffffffffffee67)))))
(check-sat)
