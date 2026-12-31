import CommonClosure

namespace C1.CommonClosure
open Lean.Grind Std Lean.Grind.OrderedRing
open C1.FiberBridges C1.FiberBridges.Tan

section Nest
variable {R : Type} [CommRing R] [LE R] [LT R] [LawfulOrderLT R]
  [IsLinearOrder R] [OrderedRing R]

def Within (c b : Cell R) :=
  0 < b.s ∧ b.xl*c.s ≤ c.xl*b.s ∧ c.xh*b.s ≤ b.xh*c.s ∧
    b.yl*c.s ≤ c.yl*b.s ∧ c.yh*b.s ≤ b.yh*c.s

theorem within_sound {b c : Cell R} {z : R × R}
    (ok : Within c b) (hz : Holds c z) : Holds b z := by
  obtain ⟨s,l,r,d,u⟩ := hz
  obtain ⟨t,L,U,D,V⟩ := ok
  have lower : ∀ a x y : R, x ≤ a*c.s → y*c.s ≤ x*b.s → y ≤ a*b.s := by
    intro a x y ha hb
    have := cross_keep s t (show (-a)*c.s ≤ -x by grind) (show (-x)*b.s ≤ (-y)*c.s by grind)
    grind
  exact ⟨t, lower _ _ _ l L, cross_keep s t r U, lower _ _ _ d D, cross_keep s t u V⟩

/-- The last stage is indexed separately. Each step checks the adjacent link. -/
inductive Chain : List (Cell R) → Cell R → Prop
  | one (b) : Chain [b] b
  | next {bs b c} : Chain bs b → Within c b → Chain (bs ++ [c]) c

theorem prefix_sound {bs : List (Cell R)} {b : Cell R} {z : R × R}
    (h : Chain bs b) (hz : Holds b z) : Represents bs z := by
  induction h with
  | one b => simpa [Represents] using hz
  | next prior link ih =>
    have before := ih (within_sound link hz)
    intro d hd
    simp only [List.mem_append, List.mem_singleton] at hd
    rcases hd with hh | rfl
    · exact before d hh
    · exact hz

/-- The target specifies all future boxes. At level n translate the old
endpoints towards the target by the factor 2^(-n), clearing denominators. -/
def TailAxis (s l h t a x : R) :=
  ∀ n : Nat, l*t - a*s ≤ (x*t-a)*s*2^n ∧ (x*t-a)*s*2^n ≤ h*t - a*s

theorem tail_axis (unbounded : ∀ d : R, 0 < d → ∀ B : R, ∃ n : Nat, B < d*2^n)
    {s l h t a x : R} (hs : 0 < s) (tail : TailAxis s l h t a x) : x*t = a := by
  have both : ∃ B, h*t - a*s ≤ B ∧ a*s - l*t ≤ B := by
    by_cases le : h*t - a*s ≤ a*s - l*t
    · exact ⟨_,le,by grind⟩
    · exact ⟨h*t - a*s,by grind,by grind⟩
  obtain ⟨B,hi,lo⟩ := both
  have zero := tail_unique unbounded (x := x*t*s) (a := a*s)
    (B := B) (by
      intro n
      obtain ⟨lb,ub⟩ := tail n
      have neg : (a*s-x*t*s)*2^n = -((x*t-a)*s*2^n) := by grind
      grind)
  by_cases e : x*t = a
  · exact e
  by_cases lt : x*t < a
  · have := mul_lt_mul_of_pos_right lt hs
    grind
  have := mul_lt_mul_of_pos_right (show a < x*t by grind) hs
  grind

theorem target_retained {c t : Cell R} {z : R × R}
    (link : Within t c) (single : t.xl = t.xh ∧ t.yl = t.yh)
    (hit : Holds t z) :
    TailAxis c.s c.xl c.xh t.s t.xl z.1 ∧ TailAxis c.s c.yl c.yh t.s t.yl z.2 := by
  obtain ⟨_,l,r,d,u⟩ := link
  obtain ⟨_,a,b,e,f⟩ := hit
  obtain ⟨x,y⟩ := single
  have xx : z.1*t.s - t.xl = 0 := by grind
  have yy : z.2*t.s - t.yl = 0 := by grind
  constructor
  · intro n
    rw [xx]
    grind
  · intro n
    rw [yy]
    grind

theorem tail_sound (unbounded : ∀ d : R, 0 < d → ∀ B : R, ∃ n : Nat, B < d*2^n)
    {bs : List (Cell R)} {c t : Cell R} {z : R × R}
    (h : Chain bs c) (link : Within t c) (pos : 0 < t.s)
    (single : t.xl = t.xh ∧ t.yl = t.yh)
    (tx : TailAxis c.s c.xl c.xh t.s t.xl z.1)
    (ty : TailAxis c.s c.yl c.yh t.s t.yl z.2) :
    Represents (bs ++ [t]) z := by
  have ex := tail_axis unbounded link.1 tx
  have ey := tail_axis unbounded link.1 ty
  exact prefix_sound (.next h link) (by unfold Holds; grind)

end Nest

section Exclusion
variable {X K : Type} {closed : K → X → Prop} {x y : X}

/-- #70 rules out only divisors of n. With an interior return on the
other side this suffices provided it names a divisor of n. -/
theorem anchor_excludes {p : K} (period : K → Nat) {n : Nat}
    (unique : ∀ q, closed q x → q = p) (divides : period p ∣ n)
    (miss : ∀ q, period q ∣ n → ¬ closed q y) :
    ¬ ∃ q, closed q x ∧ closed q y := by
  rintro ⟨q,hx,hy⟩
  exact miss q (by rw [unique q hx]; exact divides) hy

theorem sides_exclude (side : X → Side)
    (kept : ∀ p u v, closed p u → closed p v → ¬ Opposite (side u) (side v))
    (hit : Opposite (side x) (side y)) : ¬ ∃ p, closed p x ∧ closed p y := by
  rintro ⟨p,hx,hy⟩
  exact kept p x y hx hy hit

theorem misses_all (period : K → Nat) (positive : ∀ p, 0 < period p)
    (cover : ∀ n : Nat, 0 < n → ∃ m, n ∣ m ∧ ∀ p, period p ∣ m → ¬ closed p x) :
    ∀ p, ¬ closed p x := by
  intro p
  obtain ⟨m,d,miss⟩ := cover (period p) (positive p)
  exact miss p d

/-- An arbitrary cutoff can miss a later period. -/
theorem finite_gap (N : Nat) :
    ∃ inClosure : Nat → Prop, (∀ p, p ≤ N → ¬ inClosure p) ∧ ∃ p, inClosure p :=
  ⟨fun p => p = N+1, by intro p h; dsimp; omega, N+1, rfl⟩

/-- Apply #68 only on the parameter domain of its hypotheses. Absence of
all closures on ONE side removes the common-closure clause. -/
theorem outside_relation {side : Pair → X → Side} {rational periodic : Pair → Prop}
    (R : Replacement side rational periodic) (sep : X → X → Prop)
    (irreflexive : ∀ z, ¬ sep z z)
    (closure : ∀ u v, u ≠ v → (∃ p, closed p u ∧ closed p v) → sep u v)
    (reduceLine : ∀ u v, u ≠ v → ¬ (∃ p, closed p u ∧ closed p v) →
      (sep u v ↔ Separated side rational u v))
    (out : ∀ p, ¬ closed p x) :
    ¬ sep x y ↔ ¬ Separated side periodic x y := by
  have no : ¬ ∃ p, closed p x ∧ closed p y := fun ⟨p,h,_⟩ => out p h
  rw [fiberDefinition R sep (fun u v => ∃ p, closed p u ∧ closed p v)
    irreflexive closure reduceLine]
  constructor
  · rintro (rfl | h)
    · rintro ⟨i,_,hit⟩
      unfold Opposite at hit
      grind
    · exact h.2
  · exact fun h => .inr ⟨no,h⟩

end Exclusion
end C1.CommonClosure
