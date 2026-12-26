; SM64 (JP) Tick Tock Clock — Continuous f32 truncation & y-height death-plane coverage (P4)
; Expected verdict: unsat
; Proves every f32 triple (x, y, z) in (-2253, +2254)^2 x [-8269, +32767] truncates via
; MIPS trunc.w.s -> (s16) into [-2252, +2253]^2 and passes the f32 floor height check.
(set-logic QF_BVFP)
(declare-const xPos Float32)
(declare-const yPos Float32)
(declare-const zPos Float32)

; Continuous f32 box whose MIPS trunc.w.s -> s16 lands inside [-2252, +2253]^2, and yPos in [-8269, +32767]
(assert (not (fp.isNaN xPos)))
(assert (not (fp.isNaN yPos)))
(assert (not (fp.isNaN zPos)))
(assert (fp.gt xPos ((_ to_fp 8 24) #xc50cd000)))
(assert (fp.lt xPos ((_ to_fp 8 24) #x450ce000)))
(assert (fp.gt zPos ((_ to_fp 8 24) #xc50cd000)))
(assert (fp.lt zPos ((_ to_fp 8 24) #x450ce000)))
(assert (fp.geq yPos ((_ to_fp 8 24) #xc6013400)))
(assert (fp.leq yPos ((_ to_fp 8 24) #x46fffe00)))

; Exact MIPS trunc.w.s + (s16) cast = round-toward-zero to signed 16-bit integer
(define-fun x16 () (_ BitVec 16) ((_ fp.to_sbv 16) RTZ xPos))
(define-fun y16 () (_ BitVec 16) ((_ fp.to_sbv 16) RTZ yPos))
(define-fun z16 () (_ BitVec 16) ((_ fp.to_sbv 16) RTZ zPos))

(define-fun x32 () (_ BitVec 32) ((_ sign_extend 16) x16))
(define-fun z32 () (_ BitVec 32) ((_ sign_extend 16) z16))

; Exact SM64 find_floor_from_list f32 height calculation for SURFACE_DEATH_PLANE:
; nx = 0.0f, ny = 1.0f, nz = 0.0f, oo = +8191.0f
(define-fun xf () Float32 ((_ to_fp 8 24) RNE x32))
(define-fun yf () Float32 ((_ to_fp 8 24) RNE ((_ sign_extend 16) y16)))
(define-fun zf () Float32 ((_ to_fp 8 24) RNE z32))
(define-fun f0 () Float32 ((_ to_fp 8 24) #x00000000))
(define-fun f1 () Float32 ((_ to_fp 8 24) #x3f800000))
(define-fun foo () Float32 ((_ to_fp 8 24) #x45fff800))
(define-fun fm78 () Float32 ((_ to_fp 8 24) #xc29c0000))

; height = -(x*nx + nz*z + oo) / ny
(define-fun height () Float32
  (fp.div RNE (fp.neg (fp.add RNE (fp.add RNE (fp.mul RNE xf f0) (fp.mul RNE f0 zf)) foo)) f1))
; pass if NOT (yf - (height + -78.0f) < 0.0f)
(define-fun height_fails () Bool
  (fp.lt (fp.sub RNE yf (fp.add RNE height fm78)) f0))

(define-fun outside_dp_s16 () Bool
  (or (bvslt x32 #xfffff734) (bvsgt x32 #x000008cd)
      (bvslt z32 #xfffff734) (bvsgt z32 #x000008cd)))

(assert (or outside_dp_s16 height_fails))
(check-sat)
