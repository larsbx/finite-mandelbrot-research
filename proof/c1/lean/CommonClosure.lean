import TanDirect

/-!
Exact arithmetic in any linearly ordered commutative ring. Coordinates
are homogeneous, with positive denominator 4*s. No division or rounding
is used here. The interpretation in parameter space is separate below.
-/
namespace C1.CommonClosure
open Lean.Grind Std Lean.Grind.OrderedRing

section Arithmetic
variable {R : Type} [CommRing R] [LE R] [LT R] [LawfulOrderLT R]
  [IsLinearOrder R] [OrderedRing R] [DecidableLE R]

def upper (l h : R) := if -l ≤ h then h else -l
def lower (l h : R) := if 0 ≤ l then l else if h ≤ 0 then -h else 0

omit [DecidableLE R] in
theorem square_mono {a b : R} (h : a ≤ b) (ha : 0 ≤ a) : a*a ≤ b*b := by
  have := mul_le_mul_of_nonneg_left h ha
  have := mul_le_mul_of_nonneg_right h (show 0 ≤ b by grind)
  grind

theorem square_upper {l h x : R} (a : l ≤ x) (b : x ≤ h) :
    x*x ≤ upper l h * upper l h := by
  by_cases hx : 0 ≤ x
  · exact square_mono (by unfold upper; split <;> grind) hx
  · have := square_mono (show -x ≤ upper l h by unfold upper; split <;> grind)
      (show 0 ≤ -x by grind)
    grind

theorem square_lower {l h x : R} (a : l ≤ x) (b : x ≤ h) :
    lower l h * lower l h ≤ x*x := by
  unfold lower
  split
  · apply square_mono <;> grind
  · split
    · have := square_mono (show -h ≤ -x by grind) (show 0 ≤ -h by grind)
      grind
    · have := sq_nonneg (a := x)
      grind

def quad (s x y : R) := (x+4*s)*(x+4*s) + y*y ≤ s*s
def quart (s x y : R) :=
  let q := (x-s)*(x-s) + y*y
  q * (q + 4*s*(x-s)) ≤ 4*s*s*(y*y)

theorem quadratic_sound {s l h b t x y : R}
    (xl : l ≤ x) (xh : x ≤ h) (yl : b ≤ y) (yh : y ≤ t)
    (ok : upper (l+4*s) (h+4*s) * upper (l+4*s) (h+4*s) + upper b t * upper b t ≤ s*s) :
    quad s x y := by
  have := square_upper (l := l+4*s) (h := h+4*s) (x := x+4*s) (by grind) (by grind)
  have := square_upper yl yh
  unfold quad
  grind

-- The second factor need not be nonnegative. If it is negative the
-- conclusion follows directly, without multiplying bounds of mixed sign.
theorem product_bound {q Q t T r u : R} (hq : 0 ≤ q) (qQ : q ≤ Q) (ht : t ≤ T)
    (hr : 0 ≤ r) (ur : u ≤ r) (ok : Q*T ≤ u) : q*t ≤ r := by
  by_cases pos : 0 ≤ t
  · have := mul_le_mul_of_nonneg_right qQ pos
    have := mul_le_mul_of_nonneg_left ht (show 0 ≤ Q by grind)
    grind
  · have := mul_nonpos_of_nonneg_of_nonpos hq (show t ≤ 0 by grind)
    grind

def quartBound (s l h b t : R) :=
  let Q := upper (l-s) (h-s) * upper (l-s) (h-s) + upper b t * upper b t
  Q * (Q + 4*s*(h-s)) ≤ 4*s*s*(lower b t * lower b t)

theorem quartic_sound {s l h b t x y : R} (hs : 0 ≤ s)
    (xl : l ≤ x) (xh : x ≤ h) (yl : b ≤ y) (yh : y ≤ t)
    (ok : quartBound s l h b t) : quart s x y := by
  have hu := square_upper (l := l-s) (h := h-s) (x := x-s) (by grind) (by grind)
  have hv := square_upper yl yh
  have hx := sq_nonneg (a := x-s)
  have hy := sq_nonneg (a := y)
  have h4 := mul_nonneg (ofNat_nonneg (R := R) 4) hs
  have h4s := mul_nonneg h4 hs
  have ht := mul_le_mul_of_nonneg_left (show x-s ≤ h-s by grind) h4
  unfold quartBound at ok
  unfold quart
  exact product_bound (by grind) (by grind) (by grind) (mul_nonneg h4s (by grind))
    (mul_le_mul_of_nonneg_left (square_lower yl yh) h4s) ok

-- A parameter is expressed in coordinates four times its actual value.
-- The cross products in the checker compare endpoints with scales s and t.
omit [DecidableLE R] in
theorem cross_strict {s t x y a b : R} (hs : 0 < s) (ht : 0 < t)
    (hx : x*s ≤ a) (hy : b ≤ y*t) (gap : a*t < b*s) : x < y := by
  have := mul_le_mul_of_nonneg_right hx (show 0 ≤ t by grind)
  have := mul_le_mul_of_nonneg_right hy (show 0 ≤ s by grind)
  by_cases h : x < y
  · exact h
  · have := mul_le_mul_of_nonneg_right (show y ≤ x by grind)
      (show 0 ≤ s*t by have := mul_pos hs ht; grind)
    grind

omit [DecidableLE R] in
theorem cross_keep {s t x a b : R} (hs : 0 < s) (ht : 0 < t)
    (hx : x*s ≤ a) (keep : a*t ≤ b*s) : x*t ≤ b := by
  have := mul_le_mul_of_nonneg_right hx (show 0 ≤ t by grind)
  by_cases h : x*t ≤ b
  · exact h
  · have := mul_lt_mul_of_pos_right (show b < x*t by grind) hs
    grind

-- For the specified halving tail, the distance of any retained coordinate
-- from the target times 2^n stays bounded. Only the Archimedean law is needed.
omit [DecidableLE R] in
theorem tail_unique (unbounded : ∀ d : R, 0 < d → ∀ B : R, ∃ n : Nat, B < d*2^n)
    {x a B : R} (tail : ∀ n : Nat, (x-a)*2^n ≤ B ∧ (a-x)*2^n ≤ B) : x = a := by
  by_cases h : x < a
  · obtain ⟨n, hn⟩ := unbounded (a-x) (by grind) B
    have := (tail n).2
    grind
  by_cases e : x = a
  · exact e
  obtain ⟨n, hn⟩ := unbounded (x-a) (by grind) B
  have := (tail n).1
  grind

structure Cell (R : Type) where
  xl : R
  xh : R
  yl : R
  yh : R
  s : R

def Holds (b : Cell R) (z : R × R) :=
  0 < b.s ∧ b.xl ≤ z.1*b.s ∧ z.1*b.s ≤ b.xh ∧ b.yl ≤ z.2*b.s ∧ z.2*b.s ≤ b.yh

def Apart (b c : Cell R) :=
  b.xh*c.s < c.xl*b.s ∨ c.xh*b.s < b.xl*c.s ∨
  b.yh*c.s < c.yl*b.s ∨ c.yh*b.s < b.yl*c.s

omit [DecidableLE R] in
theorem apart_ne {b c : Cell R} {x y : R × R}
    (hx : Holds b x) (hy : Holds c y) (gap : Apart b c) : x ≠ y := by
  rintro rfl
  obtain ⟨s,l,r,d,u⟩ := hx
  obtain ⟨t,L,U,D,V⟩ := hy
  rcases gap with h | h | h | h
  · have := cross_strict s t r L h; grind
  · have := cross_strict t s U l h; grind
  · have := cross_strict s t u D h; grind
  · have := cross_strict t s V d h; grind

-- For a + ib a square root of 1 - 4c, the two possible fixed point
-- multipliers are 1 ± (a + ib). Factor the quartic before testing signs.
omit [DecidableLE R] [LE R] [LT R] [LawfulOrderLT R] [IsLinearOrder R] [OrderedRing R] in
theorem factor (s a b : R) :
    let x := (1 - a*a + b*b)*s
    let y := (-2*a*b)*s
    let q := (x-s)*(x-s) + y*y
    q*(q + 4*s*(x-s)) - 4*s*s*(y*y) =
      (s*s)*(s*s) * ((a*a+b*b-2*a)*(a*a+b*b+2*a)) *
        ((a*a+b*b)*(a*a+b*b)+4*(b*b)) := by
  dsimp
  grind

omit [DecidableLE R] in
theorem fixed_multiplier {s a b : R} (hs : 0 < s) (ha : 0 ≤ a)
    (test : quart s ((1-a*a+b*b)*s) ((-2*a*b)*s)) : (1-a)*(1-a)+b*b ≤ 1 := by
  by_cases h : (1-a)*(1-a)+b*b ≤ 1
  · exact h
  have first : 0 < a*a+b*b-2*a := by grind
  have second : 0 < a*a+b*b+2*a := by grind
  have norm : 0 < a*a+b*b := by grind
  have bb := sq_nonneg (a := b)
  have nn := mul_pos norm norm
  have rest : 0 < (a*a+b*b)*(a*a+b*b)+4*(b*b) := by grind
  have ss := mul_pos hs hs
  have pos := mul_pos (mul_pos (mul_pos ss ss) (mul_pos first second)) rest
  rw [← factor s a b] at pos
  unfold quart at test
  grind

omit [DecidableLE R] in
theorem two_multiplier {s a b : R} (hs : 0 < s) (c : quad s (a*s) (b*s)) :
    (a+4)*(a+4)+b*b ≤ 1 := by
  by_cases h : (a+4)*(a+4)+b*b ≤ 1
  · exact h
  have := mul_lt_mul_of_pos_right (show 1 < (a+4)*(a+4)+b*b by grind) (mul_pos hs hs)
  unfold quad at c
  grind

-- The two closed multiplier regions and #69 return/portrait soundness
-- enter separately. No assumption about generic fibers occurs here.
variable {K : Type}
structure Reading (R K : Type) [CommRing R] [LE R] [LT R] where
  main : K
  second : K
  closed : K → R × R → Prop
  returned : Cell R → K → Prop
  sqrt_exists : ∀ z : R × R, ∃ a b : R, 0 ≤ a ∧ z.1 = 1-a*a+b*b ∧ z.2 = -2*a*b
  fixed : ∀ a b : R, (1-a)*(1-a)+b*b ≤ 1 → closed main (1-a*a+b*b, -2*a*b)
  two : ∀ z : R × R, (z.1+4)*(z.1+4)+z.2*z.2 ≤ 1 → closed second z
  return_law : ∀ b p z, returned b p → Holds b z → closed p z

def Accept (G : Reading R K) (b : Cell R) (p : K) :=
  (p = G.main ∧ quartBound b.s b.xl b.xh b.yl b.yh) ∨
  (p = G.second ∧
    let u := upper (b.xl+4*b.s) (b.xh+4*b.s)
    u*u + upper b.yl b.yh * upper b.yl b.yh ≤ b.s*b.s) ∨
  G.returned b p

theorem member_sound {G : Reading R K} {b : Cell R} {p : K} {z : R × R}
    (ok : Accept G b p) (hz : Holds b z) : G.closed p z := by
  obtain ⟨hs,xl,xh,yl,yh⟩ := hz
  rcases ok with ⟨rfl,test⟩ | ⟨rfl,test⟩ | ret
  · have h := quartic_sound (by grind) xl xh yl yh test
    obtain ⟨a,c,ha,ex,ey⟩ := G.sqrt_exists z
    rw [ex,ey] at h
    rw [show z = (1-a*a+c*c,-2*a*c) from Prod.ext ex ey]
    exact G.fixed a c (fixed_multiplier hs ha h)
  · exact G.two z (two_multiplier hs (quadratic_sound xl xh yl yh test))
  · exact G.return_law b p z ret ⟨hs,xl,xh,yl,yh⟩

def Represents (stages : List (Cell R)) (z : R × R) :=
  ∀ b ∈ stages, Holds b z

def Common (G : Reading R K) (x y : R × R) := ∃ p, G.closed p x ∧ G.closed p y

theorem replay {G : Reading R K} {a b : List (Cell R)} {x y : R × R} {p : K}
    {i j : Nat} {c d : Cell R} (hx : Represents a x) (hy : Represents b y)
    (left : a[i]? = some c) (right : b[j]? = some d)
    (first : Accept G c p) (second : Accept G d p) : Common G x y := by
  exact ⟨p, member_sound first (hx c (List.mem_of_getElem? left)),
    member_sound second (hy d (List.mem_of_getElem? right))⟩

omit [DecidableLE R] in
theorem different_fibers {G : Reading R K} {a b : List (Cell R)} {x y : R × R}
    (fiber : R × R → R × R → Prop)
    (cor53 : ∀ p z w, G.closed p z → fiber z w → z = w)
    (hx : Represents a x) (hy : Represents b y) (shared : Common G x y)
    {c d : Cell R} (l : c ∈ a) (r : d ∈ b) (gap : Apart c d) : ¬ fiber x y := by
  obtain ⟨p,tx,_⟩ := shared
  exact fun f => apart_ne (hx c l) (hy d r) gap (cor53 p x y tx f)

end Arithmetic
end C1.CommonClosure
